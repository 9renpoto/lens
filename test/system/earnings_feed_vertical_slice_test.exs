defmodule Lens.System.EarningsFeedVerticalSliceTest do
  use Lens.DataCase, async: false

  import Phoenix.ConnTest
  import OpenApiSpex.TestAssertions

  alias Lens.Content
  alias Lens.Content.Document
  alias Lens.Earnings.{Original, Release, RustFS}
  alias Lens.Ingestion.Material

  @endpoint LensWeb.Endpoint

  @direct_pdf_v1 "%PDF-1.7\ndirect-report-v1"
  @direct_pdf_v2 "%PDF-1.7\ndirect-report-v2"
  @rsshub_pdf_v1 "%PDF-1.7\nrsshub-report-v1"
  @rsshub_pdf_v2 "%PDF-1.7\nrsshub-report-v2"
  @empty_pdf "%PDF-1.7\nempty-scanned-pdf"

  defmodule SentryTransport do
    @behaviour Sentry.HTTPClient

    @impl true
    def post(_url, _headers, body) do
      Agent.update(__MODULE__, fn envelopes -> envelopes ++ [IO.iodata_to_binary(body)] end)
      {:ok, 200, [], "{}"}
    end
  end

  defmodule FixturePDFExtractor do
    @direct_pdf_v1 "%PDF-1.7\ndirect-report-v1"
    @direct_pdf_v2 "%PDF-1.7\ndirect-report-v2"
    @rsshub_pdf_v1 "%PDF-1.7\nrsshub-report-v1"
    @rsshub_pdf_v2 "%PDF-1.7\nrsshub-report-v2"
    @empty_pdf "%PDF-1.7\nempty-scanned-pdf"

    def extract(@direct_pdf_v1, _options),
      do:
        {:ok,
         %{text: "DirectPDFVersionOne revenue increased in the quarter.", version: "fixture"}}

    def extract(@direct_pdf_v2, _options),
      do: {:ok, %{text: "DirectPDFVersionTwo revised guidance summary.", version: "fixture"}}

    def extract(@rsshub_pdf_v1, _options),
      do: {:ok, %{text: "RsshubPDFVersionOne 初回変換後のPDF本文。", version: "fixture"}}

    def extract(@rsshub_pdf_v2, _options),
      do: {:ok, %{text: "RsshubPDFVersionTwo 改訂版のPDF本文。", version: "fixture"}}

    def extract(@empty_pdf, _options),
      do: {:ok, %{text: "   ", version: "fixture"}}
  end

  test "verifies direct and RSSHub-style earnings feeds end to end with revisions and sanitized Sentry reporting" do
    configure_pdf_storage()
    envelopes = configure_sentry()
    requests = start_supervised!({Agent, fn -> [] end}, id: :material_requests)

    publisher_state =
      start_supervised!(
        {Agent,
         fn ->
           %{
             feed_phase: :baseline,
             html_version: :v1,
             pdf_version: :v1,
             rsshub_html_version: :v1,
             rsshub_pdf_version: :v1
           }
         end},
        id: :publisher_state
      )

    rsshub_phase = start_supervised!({Agent, fn -> :baseline end}, id: :rsshub_phase)

    publisher_url =
      serve(:publisher, fn conn, _options ->
        base_url = request_origin(conn)
        state = Agent.get(publisher_state, & &1)

        case conn.request_path do
          "/direct-feed.xml" ->
            respond(conn, "application/rss+xml", direct_rss_feed(base_url, state.feed_phase))

          "/direct/baseline" ->
            record_request(requests, conn.request_path)

            respond(
              conn,
              "text/html",
              "<article class='release'><h1>Baseline</h1><p>DirectBaselineOnly</p></article>"
            )

          "/direct/baseline.pdf" ->
            record_request(requests, conn.request_path)
            respond(conn, "application/pdf", @direct_pdf_v1)

          "/direct/release" ->
            record_request(requests, conn.request_path)

            case state.html_version do
              :v1 ->
                respond(
                  conn,
                  "text/html",
                  "<article class='release' data-raw='unretained'><h1>Direct Release</h1><p>DirectHtmlVersionOne revenue rose.</p><a href='/direct/detail#summary'>Detail link</a></article>"
                )

              :v2 ->
                respond(
                  conn,
                  "text/html",
                  "<article class='release'><h1>Direct Release Revised</h1><p>DirectHtmlVersionTwo corrected operating profit.</p><a href='/direct/detail#revised'>Revised detail</a></article>"
                )

              :error ->
                conn
                |> Plug.Conn.put_resp_content_type("text/html")
                |> Plug.Conn.send_resp(503, "private-upstream-replacement-detail")
            end

          "/direct/report.pdf" ->
            record_request(requests, conn.request_path)
            bytes = if state.pdf_version == :v2, do: @direct_pdf_v2, else: @direct_pdf_v1
            respond(conn, "application/pdf", bytes)

          "/direct/failing" ->
            record_request(requests, conn.request_path)

            conn
            |> Plug.Conn.put_resp_content_type("text/html")
            |> Plug.Conn.send_resp(503, "private-upstream-detail")

          "/direct/unsupported" ->
            record_request(requests, conn.request_path)

            respond(
              conn,
              "text/html",
              "<article class='release'><h1>Direct Unsupported</h1><p>DirectUnsupportedContainer</p></article>"
            )

          "/direct/sheet.xlsx" ->
            record_request(requests, conn.request_path)

            respond(
              conn,
              "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
              "synthetic spreadsheet"
            )

          "/direct/empty-page" ->
            record_request(requests, conn.request_path)

            respond(
              conn,
              "text/html",
              "<article class='release'><h1>Empty PDF Item</h1><p>DirectEmptyPdfNotice</p><a href='/direct/empty.pdf'>PDF</a></article>"
            )

          "/direct/empty.pdf" ->
            record_request(requests, conn.request_path)
            respond(conn, "application/pdf", @empty_pdf)

          "/direct/independent" ->
            record_request(requests, conn.request_path)

            respond(
              conn,
              "text/html",
              "<article class='release'><h1>Independent Release</h1><p>DirectIndependentHealthy</p></article>"
            )

          "/rsshub/baseline" ->
            record_request(requests, conn.request_path)

            respond(
              conn,
              "text/html",
              "<article class='release'><h1>RSSHub Baseline</h1><p>RsshubBaselineOnly</p></article>"
            )

          "/rsshub/denied" ->
            record_request(requests, conn.request_path)

            respond(
              conn,
              "text/html",
              "<article class='release'><h1>Denied</h1><p>DeniedOriginBody</p></article>"
            )

          "/rsshub/release" ->
            record_request(requests, conn.request_path)

            body =
              case state.rsshub_html_version do
                :v1 ->
                  "<article class='release'><h1>RSSHub Release</h1><p>RsshubHtmlVersionOne 合成開示の本文。</p></article>"

                :v2 ->
                  "<article class='release'><h1>RSSHub Release Revised</h1><p>RsshubHtmlVersionTwo 訂正後の本文。</p></article>"
              end

            respond(conn, "text/html", body)

          "/rsshub/report.pdf" ->
            record_request(requests, conn.request_path)
            bytes = if state.rsshub_pdf_version == :v2, do: @rsshub_pdf_v2, else: @rsshub_pdf_v1
            respond(conn, "application/pdf", bytes)

          "/rsshub/ambiguous" ->
            record_request(requests, conn.request_path)
            respond(conn, "text/html", "<main><p>UnscopedListingBody</p></main>")
        end
      end)

    rsshub_url =
      serve(:rsshub, fn conn, _options ->
        case conn.request_path do
          "/example/earnings" ->
            respond(
              conn,
              "application/atom+xml",
              rsshub_atom_feed(request_origin(conn), publisher_url, Agent.get(rsshub_phase, & &1))
            )
        end
      end)

    # 1. Direct publisher feed lifecycle
    direct_id =
      create_source(%{
        ingestion_mode: "earnings_updates",
        feed_format: "rss_2_0",
        acquisition_kind: "direct",
        publisher_authority: "official",
        endpoint_url: publisher_url <> "/direct-feed.xml",
        poll_interval_seconds: 300,
        acquisition_metadata: %{
          "material_origins" => [publisher_url],
          "html_selector" => "article.release"
        }
      })

    # Initial poll establishes baseline only; existing items are neither acquired nor indexed.
    assert %{outcome: :success, update_signals: [], materials: [], material_errors: []} =
             Lens.Ingestion.ingest(direct_id, materials: [extractor: FixturePDFExtractor])

    assert Content.get_source!(direct_id).feed_baselined_at
    assert drain_requests(requests) == []
    assert search_results("DirectBaselineOnly") == []
    assert Repo.aggregate(Document, :count) == 0
    assert Repo.aggregate(Material, :count) == 0

    # Subsequent poll detects one new HTML + PDF item and indexes both.
    Agent.update(publisher_state, &%{&1 | feed_phase: :new_release})

    assert %{
             outcome: :success,
             update_signals: [%{change: :new}],
             materials: [html_v1, pdf_v1],
             material_errors: []
           } = Lens.Ingestion.ingest(direct_id, materials: [extractor: FixturePDFExtractor])

    assert Enum.sort(drain_requests(requests)) == ["/direct/release", "/direct/report.pdf"]

    assert [
             %{
               "id" => html_v1_id,
               "resource_type" => "feed_material",
               "original_id" => nil,
               "provenance_url" => html_v1_provenance_url
             }
           ] = search_results("DirectHtmlVersionOne")

    assert html_v1_id == html_v1.id
    assert html_v1_provenance_url == "/api/feed-materials/#{html_v1.id}"

    assert [
             %{
               "id" => pdf_v1_id,
               "resource_type" => "feed_material",
               "original_id" => pdf_v1_original_id,
               "provenance_url" => pdf_v1_provenance_url
             }
           ] = search_results("DirectPDFVersionOne")

    assert pdf_v1_id == pdf_v1.id
    assert pdf_v1_original_id == pdf_v1.original_id
    assert pdf_v1_provenance_url == "/api/feed-materials/#{pdf_v1.id}"

    html_material_response =
      build_conn() |> get(html_v1_provenance_url) |> json_response(200)

    assert_response_schema(html_material_response, "FeedMaterialResponse", LensWeb.ApiSpec.spec())

    assert %{
             "material" => %{
               "id" => ^html_v1_id,
               "kind" => "html",
               "original_id" => nil,
               "previous_revision_id" => nil,
               "text" => html_v1_text,
               "provenance" => %{"links" => [%{"fragment" => "summary"}]}
             }
           } = html_material_response

    assert html_v1_text =~ "DirectHtmlVersionOne"
    refute html_v1_text =~ "<article"

    pdf_material_response =
      build_conn() |> get(pdf_v1_provenance_url) |> json_response(200)

    assert_response_schema(pdf_material_response, "FeedMaterialResponse", LensWeb.ApiSpec.spec())

    assert %{
             "material" => %{
               "id" => ^pdf_v1_id,
               "kind" => "pdf",
               "original_id" => ^pdf_v1_original_id,
               "previous_revision_id" => nil,
               "text" => pdf_v1_text
             }
           } = pdf_material_response

    assert pdf_v1_text =~ "DirectPDFVersionOne"

    assert @direct_pdf_v1 ==
             build_conn()
             |> get("/api/earnings/originals/#{pdf_v1_original_id}")
             |> response(200)

    assert Repo.aggregate(Release, :count) == 0

    assert [initial_publication_envelope] = drain_envelopes(envelopes)
    assert initial_publication_envelope =~ "publication"
    assert initial_publication_envelope =~ "issuer_unconfigured"
    refute initial_publication_envelope =~ publisher_url
    refute initial_publication_envelope =~ direct_id

    # Unchanged re-poll performs no duplicate material acquisition or indexing.
    assert %{outcome: :success, update_signals: [], materials: [], material_errors: []} =
             Lens.Ingestion.ingest(direct_id, materials: [extractor: FixturePDFExtractor])

    assert drain_requests(requests) == []
    material_count_before_revision = Repo.aggregate(Material, :count)

    # Feed-visible revision + mixed errors + independent healthy item in the same poll.
    Agent.update(publisher_state, fn state ->
      %{state | feed_phase: :revision_and_errors, html_version: :v2, pdf_version: :v2}
    end)

    revision_result =
      Lens.Ingestion.ingest(direct_id, materials: [extractor: FixturePDFExtractor])

    assert revision_result.outcome == :success
    assert length(revision_result.material_errors) == 3

    assert Enum.sort(Enum.map(revision_result.material_errors, &{&1.stage, &1.reason})) == [
             {:acquisition, :http_error},
             {:acquisition, :unsupported_format},
             {:extraction, :invalid_text}
           ]

    # Revised HTML and PDF supersede v1 in ordinary search; independent healthy item succeeds.
    assert search_results("DirectHtmlVersionOne") == []
    assert search_results("DirectPDFVersionOne") == []
    assert [%{"id" => html_v2_id}] = search_results("DirectHtmlVersionTwo")

    assert [%{"id" => pdf_v2_id, "original_id" => pdf_v2_original_id}] =
             search_results("DirectPDFVersionTwo")

    assert [%{"id" => _independent_id}] = search_results("DirectIndependentHealthy")
    assert Repo.aggregate(Material, :count) > material_count_before_revision

    # Current and historical revisions remain explicitly readable via provenance & original APIs.
    assert %{
             "material" => %{
               "previous_revision_id" => ^html_v1_id,
               "text" => html_v2_text
             }
           } = build_conn() |> get("/api/feed-materials/#{html_v2_id}") |> json_response(200)

    assert html_v2_text =~ "DirectHtmlVersionTwo"

    assert %{"material" => %{"text" => old_html_text}} =
             build_conn() |> get("/api/feed-materials/#{html_v1_id}") |> json_response(200)

    assert old_html_text =~ "DirectHtmlVersionOne"

    assert %{
             "material" => %{
               "previous_revision_id" => ^pdf_v1_id,
               "original_id" => ^pdf_v2_original_id
             }
           } = build_conn() |> get("/api/feed-materials/#{pdf_v2_id}") |> json_response(200)

    assert %{"material" => %{"original_id" => ^pdf_v1_original_id}} =
             build_conn() |> get("/api/feed-materials/#{pdf_v1_id}") |> json_response(200)

    assert @direct_pdf_v1 ==
             build_conn()
             |> get("/api/earnings/originals/#{pdf_v1_original_id}")
             |> response(200)

    assert @direct_pdf_v2 ==
             build_conn()
             |> get("/api/earnings/originals/#{pdf_v2_original_id}")
             |> response(200)

    refute pdf_v1_original_id == pdf_v2_original_id
    assert Repo.aggregate(Original, :count) == 3

    # Sanitized diagnostics reach the Sentry interface without private details or DB error storage.
    direct_envelopes = drain_envelopes(envelopes)
    assert length(direct_envelopes) == 4

    for body <- direct_envelopes do
      assert body =~ "Earnings ingestion"
      refute body =~ direct_id
      refute body =~ publisher_url
      refute body =~ "/direct/failing"
      refute body =~ "private-upstream-detail"
      refute body =~ "DirectHtmlVersionTwo"
    end

    assert Enum.any?(direct_envelopes, &(&1 =~ "acquisition"))
    assert Enum.any?(direct_envelopes, &(&1 =~ "extraction"))
    assert Enum.any?(direct_envelopes, &(&1 =~ "publication"))
    assert Content.get_source!(direct_id).last_error == nil

    # Failed replacement preserves the last successful revision in ordinary search.
    Agent.update(publisher_state, &%{&1 | feed_phase: :failed_replacement, html_version: :error})

    assert %{outcome: :success, material_errors: [%{stage: :acquisition, reason: :http_error}]} =
             Lens.Ingestion.ingest(direct_id, materials: [extractor: FixturePDFExtractor])

    assert [%{"id" => ^html_v2_id}] = search_results("DirectHtmlVersionTwo")

    failed_envelopes = drain_envelopes(envelopes)
    assert [failed_envelope] = failed_envelopes
    assert failed_envelope =~ "acquisition"
    refute failed_envelope =~ "private-upstream-replacement-detail"
    refute failed_envelope =~ publisher_url
    drain_requests(requests)

    # 2. RSSHub-style Atom feed lifecycle (distinct RSSHub origin relaying publisher materials)
    rsshub_id =
      create_source(%{
        ingestion_mode: "earnings_updates",
        feed_format: "atom",
        acquisition_kind: "rsshub",
        publisher_authority: "official",
        original_feed_url: publisher_url <> "/original.atom",
        endpoint_url: rsshub_url <> "/example/earnings",
        poll_interval_seconds: 300,
        acquisition_metadata: %{
          "route" => "example/earnings",
          "material_origins" => [rsshub_url],
          "html_selector" => "article.release"
        }
      })

    # Baseline Atom entry is not acquired or indexed.
    assert %{outcome: :success, update_signals: [], materials: [], material_errors: []} =
             Lens.Ingestion.ingest(rsshub_id, materials: [extractor: FixturePDFExtractor])

    assert rsshub_baseline = Content.get_source!(rsshub_id).feed_baselined_at
    assert drain_requests(requests) == []
    assert search_results("RsshubBaselineOnly") == []

    # RSSHub's own origin does not authorize fetching publisher materials.
    Agent.update(rsshub_phase, fn _ -> :denied_origin end)

    assert %{
             outcome: :success,
             materials: [],
             material_errors: [%{stage: :acquisition, reason: :url_not_allowed}]
           } = Lens.Ingestion.ingest(rsshub_id, materials: [extractor: FixturePDFExtractor])

    assert drain_requests(requests) == []
    assert [origin_envelope] = drain_envelopes(envelopes)
    assert origin_envelope =~ "acquisition"
    refute origin_envelope =~ rsshub_url
    refute origin_envelope =~ publisher_url
    refute origin_envelope =~ rsshub_id

    # Configuring publisher_url in material_origins preserves the Atom baseline.
    assert %{"source" => %{"feed_baselined_at" => _}} =
             build_conn()
             |> patch("/api/sources/#{rsshub_id}", %{
               source: %{
                 acquisition_metadata: %{
                   "route" => "example/earnings",
                   "material_origins" => [publisher_url],
                   "html_selector" => "article.release"
                 }
               }
             })
             |> json_response(200)

    assert Content.get_source!(rsshub_id).feed_baselined_at == rsshub_baseline

    # New Atom entry acquires and indexes publisher HTML + PDF.
    Agent.update(rsshub_phase, fn _ -> :new_release end)

    assert %{
             outcome: :success,
             materials: [rsshub_html_v1, rsshub_pdf_v1],
             material_errors: []
           } = Lens.Ingestion.ingest(rsshub_id, materials: [extractor: FixturePDFExtractor])

    assert [%{"id" => rsshub_html_v1_id}] = search_results("RsshubHtmlVersionOne")

    assert [%{"id" => rsshub_pdf_v1_id, "original_id" => rsshub_pdf_v1_orig}] =
             search_results("RsshubPDFVersionOne")

    assert rsshub_html_v1_id == rsshub_html_v1.id
    assert rsshub_pdf_v1_id == rsshub_pdf_v1.id

    assert @rsshub_pdf_v1 ==
             build_conn()
             |> get("/api/earnings/originals/#{rsshub_pdf_v1_orig}")
             |> response(200)

    assert [rsshub_pub_v1] = drain_envelopes(envelopes)
    assert rsshub_pub_v1 =~ "publication"
    refute rsshub_pub_v1 =~ rsshub_url

    # Unchanged Atom poll performs no duplicate work.
    drain_requests(requests)

    assert %{outcome: :success, update_signals: [], materials: [], material_errors: []} =
             Lens.Ingestion.ingest(rsshub_id, materials: [extractor: FixturePDFExtractor])

    assert drain_requests(requests) == []

    # Feed-visible Atom revision + ambiguous HTML item in the same poll.
    Agent.update(publisher_state, &%{&1 | rsshub_html_version: :v2, rsshub_pdf_version: :v2})
    Agent.update(rsshub_phase, fn _ -> :revision_and_ambiguous end)

    assert %{
             outcome: :success,
             material_errors: [%{stage: :association, reason: :ambiguous_material}]
           } = Lens.Ingestion.ingest(rsshub_id, materials: [extractor: FixturePDFExtractor])

    assert search_results("RsshubHtmlVersionOne") == []
    assert search_results("RsshubPDFVersionOne") == []
    assert [%{"id" => rsshub_html_v2_id}] = search_results("RsshubHtmlVersionTwo")

    assert [%{"id" => rsshub_pdf_v2_id, "original_id" => rsshub_pdf_v2_orig}] =
             search_results("RsshubPDFVersionTwo")

    assert %{"material" => %{"previous_revision_id" => ^rsshub_html_v1_id}} =
             build_conn() |> get("/api/feed-materials/#{rsshub_html_v2_id}") |> json_response(200)

    assert %{"material" => %{"previous_revision_id" => ^rsshub_pdf_v1_id}} =
             build_conn() |> get("/api/feed-materials/#{rsshub_pdf_v2_id}") |> json_response(200)

    assert @rsshub_pdf_v1 ==
             build_conn()
             |> get("/api/earnings/originals/#{rsshub_pdf_v1_orig}")
             |> response(200)

    assert @rsshub_pdf_v2 ==
             build_conn()
             |> get("/api/earnings/originals/#{rsshub_pdf_v2_orig}")
             |> response(200)

    rsshub_envelopes = drain_envelopes(envelopes)
    assert length(rsshub_envelopes) == 2
    assert Enum.any?(rsshub_envelopes, &(&1 =~ "association"))
    assert Enum.any?(rsshub_envelopes, &(&1 =~ "publication"))

    for envelope <- rsshub_envelopes do
      refute envelope =~ rsshub_url
      refute envelope =~ publisher_url
      refute envelope =~ "UnscopedListingBody"
    end
  end

  @tag skip: not match?({:unix, :linux}, :os.type())
  test "extracts, searches, and revises real PDF fixtures through the native PDF runner" do
    configure_pdf_storage()
    envelopes = configure_sentry()

    v1_bytes = File.read!("test/fixtures/earnings-text.pdf")
    v2_bytes = File.read!("test/fixtures/first-poll-supplement.pdf")
    image_only_bytes = File.read!("test/fixtures/earnings-image.pdf")

    phase = start_supervised!({Agent, fn -> :baseline end}, id: :native_pdf_phase)

    publisher_url =
      serve(:native_pdf_publisher, fn conn, _options ->
        base_url = request_origin(conn)
        current = Agent.get(phase, & &1)

        case conn.request_path do
          "/feed.xml" ->
            respond(conn, "application/rss+xml", native_pdf_rss_feed(base_url, current))

          "/report.pdf" ->
            bytes =
              case current do
                :v1 -> v1_bytes
                :v2 -> v2_bytes
                :image_only -> image_only_bytes
                _ -> v1_bytes
              end

            respond(conn, "application/pdf", bytes)
        end
      end)

    source_id =
      create_source(%{
        ingestion_mode: "earnings_updates",
        feed_format: "rss_2_0",
        acquisition_kind: "direct",
        publisher_authority: "official",
        endpoint_url: publisher_url <> "/feed.xml",
        poll_interval_seconds: 300,
        acquisition_metadata: %{"material_origins" => [publisher_url]}
      })

    assert %{outcome: :success, materials: [], material_errors: []} =
             Lens.Ingestion.ingest(source_id)

    Agent.update(phase, fn _ -> :v1 end)

    assert %{outcome: :success, materials: [pdf_v1], material_errors: []} =
             Lens.Ingestion.ingest(source_id)

    assert [%{"id" => pdf_v1_id, "original_id" => orig_v1}] =
             search_results("営業利益は前年同期比で増加")

    assert pdf_v1_id == pdf_v1.id
    assert [_] = drain_envelopes(envelopes)

    Agent.update(phase, fn _ -> :v2 end)

    assert %{outcome: :success, materials: [pdf_v2], material_errors: []} =
             Lens.Ingestion.ingest(source_id)

    assert [_] = drain_envelopes(envelopes)

    assert search_results("営業利益は前年同期比で増加") == []
    assert [%{"id" => pdf_v2_id, "original_id" => orig_v2}] = search_results("決算補足資料")
    assert pdf_v2_id == pdf_v2.id

    assert %{"material" => %{"previous_revision_id" => ^pdf_v1_id}} =
             build_conn() |> get("/api/feed-materials/#{pdf_v2_id}") |> json_response(200)

    assert v1_bytes ==
             build_conn() |> get("/api/earnings/originals/#{orig_v1}") |> response(200)

    assert v2_bytes ==
             build_conn() |> get("/api/earnings/originals/#{orig_v2}") |> response(200)

    # Empty image-only PDF fails extraction cleanly and keeps v2 searchable.
    Agent.update(phase, fn _ -> :image_only end)

    assert %{
             outcome: :success,
             material_errors: [%{stage: :extraction, reason: :extraction_failed}]
           } =
             Lens.Ingestion.ingest(source_id)

    assert [%{"id" => ^pdf_v2_id}] = search_results("決算補足資料")
    assert [envelope] = drain_envelopes(envelopes)
    assert envelope =~ "extraction"
    refute envelope =~ publisher_url
    refute envelope =~ source_id
  end

  defp create_source(attrs) do
    conn = build_conn() |> post("/api/sources", %{source: attrs})
    %{"source" => %{"id" => id}} = json_response(conn, 201)
    id
  end

  defp search_results(query) do
    %{"results" => results} =
      build_conn() |> get("/api/search", %{q: query}) |> json_response(200)

    results
  end

  defp direct_rss_feed(base_url, phase) do
    items =
      case phase do
        :baseline ->
          """
          <item>
            <guid>direct-baseline</guid>
            <title>Direct Baseline</title>
            <link>#{base_url}/direct/baseline</link>
            <enclosure url="#{base_url}/direct/baseline.pdf" type="application/pdf"/>
          </item>
          """

        :new_release ->
          """
          <item>
            <guid>direct-release</guid>
            <title>Direct Release V1</title>
            <link>#{base_url}/direct/release</link>
            <enclosure url="#{base_url}/direct/report.pdf" type="application/pdf"/>
          </item>
          """

        :revision_and_errors ->
          """
          <item>
            <guid>direct-release</guid>
            <title>Direct Release V2</title>
            <link>#{base_url}/direct/release</link>
            <description>Feed-visible revision 2</description>
            <enclosure url="#{base_url}/direct/report.pdf" type="application/pdf"/>
          </item>
          <item>
            <guid>direct-failing</guid>
            <title>Direct Failing</title>
            <link>#{base_url}/direct/failing</link>
          </item>
          <item>
            <guid>direct-unsupported</guid>
            <title>Direct Unsupported</title>
            <link>#{base_url}/direct/unsupported</link>
            <enclosure url="#{base_url}/direct/sheet.xlsx" type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"/>
          </item>
          <item>
            <guid>direct-empty-pdf</guid>
            <title>Direct Empty PDF</title>
            <link>#{base_url}/direct/empty-page</link>
          </item>
          <item>
            <guid>direct-independent</guid>
            <title>Direct Independent</title>
            <link>#{base_url}/direct/independent</link>
          </item>
          """

        :failed_replacement ->
          """
          <item>
            <guid>direct-release</guid>
            <title>Direct Release V3</title>
            <link>#{base_url}/direct/release</link>
            <description>Feed-visible failed replacement</description>
          </item>
          """
      end

    """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0">
      <channel>
        <title>Direct Earnings Feed</title>
        <link>#{base_url}/</link>
        #{items}
      </channel>
    </rss>
    """
  end

  defp rsshub_atom_feed(rsshub_url, publisher_url, phase) do
    entries =
      case phase do
        :baseline ->
          """
          <entry>
            <id>rsshub-baseline</id>
            <title>RSSHub Baseline</title>
            <updated>2026-10-01T09:00:00Z</updated>
            <link rel="alternate" href="#{publisher_url}/rsshub/baseline"/>
          </entry>
          """

        :denied_origin ->
          """
          <entry>
            <id>rsshub-denied</id>
            <title>RSSHub Denied</title>
            <updated>2026-10-02T09:00:00Z</updated>
            <link rel="alternate" href="#{publisher_url}/rsshub/denied"/>
          </entry>
          """

        :new_release ->
          """
          <entry>
            <id>rsshub-release</id>
            <title>RSSHub Release V1</title>
            <updated>2026-10-03T09:00:00Z</updated>
            <link rel="alternate" href="#{publisher_url}/rsshub/release"/>
            <link rel="enclosure" href="#{publisher_url}/rsshub/report.pdf" type="application/pdf"/>
          </entry>
          """

        :revision_and_ambiguous ->
          """
          <entry>
            <id>rsshub-release</id>
            <title>RSSHub Release V2</title>
            <updated>2026-10-04T09:00:00Z</updated>
            <link rel="alternate" href="#{publisher_url}/rsshub/release"/>
            <link rel="enclosure" href="#{publisher_url}/rsshub/report.pdf" type="application/pdf"/>
          </entry>
          <entry>
            <id>rsshub-ambiguous</id>
            <title>RSSHub Ambiguous</title>
            <updated>2026-10-04T09:05:00Z</updated>
            <link rel="alternate" href="#{publisher_url}/rsshub/ambiguous"/>
          </entry>
          """
      end

    """
    <?xml version="1.0" encoding="UTF-8"?>
    <feed xmlns="http://www.w3.org/2005/Atom">
      <title>RSSHub Synthetic Earnings Route</title>
      <id>#{rsshub_url}/example/earnings</id>
      <link rel="self" href="#{rsshub_url}/example/earnings"/>
      #{entries}
    </feed>
    """
  end

  defp native_pdf_rss_feed(base_url, phase) do
    items =
      case phase do
        :baseline ->
          ""

        :v1 ->
          "<item><guid>native-pdf</guid><title>Native PDF V1</title><link>#{base_url}/report.pdf</link></item>"

        :v2 ->
          "<item><guid>native-pdf</guid><title>Native PDF V2</title><link>#{base_url}/report.pdf</link><description>Updated PDF</description></item>"

        :image_only ->
          "<item><guid>native-pdf</guid><title>Native PDF V3</title><link>#{base_url}/report.pdf</link><description>Scanned PDF</description></item>"
      end

    """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0">
      <channel>
        <title>Native PDF Feed</title>
        <link>#{base_url}/</link>
        #{items}
      </channel>
    </rss>
    """
  end

  defp configure_pdf_storage do
    objects = start_supervised!({Agent, fn -> %{} end}, id: :e2e_pdf_objects)

    endpoint =
      serve(:e2e_pdf_storage, fn conn, _options ->
        key = conn.request_path

        case conn.method do
          "PUT" ->
            assert Plug.Conn.get_req_header(conn, "if-none-match") == ["*"]
            {:ok, bytes, conn} = Plug.Conn.read_body(conn)

            status =
              Agent.get_and_update(objects, fn stored ->
                status = if Map.has_key?(stored, key), do: 412, else: 200
                {status, Map.put_new(stored, key, bytes)}
              end)

            Plug.Conn.send_resp(conn, status, "")

          "GET" ->
            case Agent.get(objects, &Map.fetch(&1, key)) do
              {:ok, bytes} -> respond(conn, "application/pdf", bytes)
              :error -> Plug.Conn.send_resp(conn, 404, "")
            end
        end
      end)

    previous = Application.fetch_env!(:lens, RustFS)
    Application.put_env(:lens, RustFS, Keyword.put(previous, :endpoint, endpoint))
    on_exit(fn -> Application.put_env(:lens, RustFS, previous) end)
  end

  defp configure_sentry do
    pid =
      start_supervised!(%{
        id: SentryTransport,
        start: {Agent, :start_link, [fn -> [] end, [name: SentryTransport]]}
      })

    Sentry.Test.Config.put(
      dsn: "https://public@example.test/1",
      send_result: :sync,
      dedup_events: false,
      client: SentryTransport
    )

    on_exit(fn -> Sentry.Test.Config.put(dsn: nil) end)
    pid
  end

  defp drain_envelopes(envelopes) do
    Agent.get_and_update(envelopes, fn items -> {items, []} end)
  end

  defp record_request(requests, path) do
    Agent.update(requests, fn items -> items ++ [path] end)
  end

  defp drain_requests(requests) do
    Agent.get_and_update(requests, fn items -> {items, []} end)
  end

  defp serve(id, plug) do
    spec = Supervisor.child_spec({Bandit, plug: plug, ip: {127, 0, 0, 1}, port: 0}, id: id)
    pid = start_supervised!(spec)
    {:ok, {{127, 0, 0, 1}, port}} = ThousandIsland.listener_info(pid)
    "http://127.0.0.1:#{port}"
  end

  defp request_origin(conn), do: "http://" <> hd(Plug.Conn.get_req_header(conn, "host"))

  defp respond(conn, content_type, body) do
    conn
    |> Plug.Conn.put_resp_content_type(content_type)
    |> Plug.Conn.send_resp(200, body)
  end
end
