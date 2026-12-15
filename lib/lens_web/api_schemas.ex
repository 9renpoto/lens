defmodule LensWeb.ApiSchemas do
  @moduledoc false

  alias OpenApiSpex.Schema

  defmodule EarningsOriginalUnavailableResponse do
    require OpenApiSpex

    @reasons ~w(not_found integrity_error original_unavailable not_configured invalid_configuration destination_mismatch unauthorized timeout transport_error unavailable invalid_reference conflict storage_error)
    def reasons, do: @reasons

    OpenApiSpex.schema(%{
      title: "EarningsOriginalUnavailableResponse",
      type: :object,
      additionalProperties: false,
      properties: %{
        error: %Schema{type: :string, enum: ["original_unavailable"]},
        original_id: %Schema{type: :string, format: :uuid},
        reason: %Schema{type: :string, enum: @reasons}
      },
      required: [:error, :original_id, :reason]
    })
  end

  defmodule HealthResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "HealthResponse",
      type: :object,
      properties: %{status: %Schema{type: :string, enum: ["ok"]}},
      required: [:status]
    })
  end

  defmodule ReadyResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "ReadyResponse",
      type: :object,
      properties: %{status: %Schema{type: :string, enum: ["ready"]}},
      required: [:status]
    })
  end

  defmodule UnavailableResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "UnavailableResponse",
      type: :object,
      properties: %{status: %Schema{type: :string, enum: ["unavailable"]}},
      required: [:status]
    })
  end

  defmodule ErrorResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "ErrorResponse",
      type: :object,
      properties: %{error: %Schema{type: :string}},
      required: [:error]
    })
  end

  defmodule ValidationErrorsResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "ValidationErrorsResponse",
      type: :object,
      properties: %{
        errors: %Schema{
          type: :object,
          additionalProperties: %Schema{type: :array, items: %Schema{type: :string}}
        }
      },
      required: [:errors]
    })
  end

  defmodule AcquisitionMetadata do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "AcquisitionMetadata",
      type: :object,
      additionalProperties: true,
      description:
        "Bounded JSON metadata (max 16,384 encoded bytes; credential keys authorization, cookie, password, and token are rejected). For earnings_updates material acquisition, material_origins is required.",
      properties: %{
        material_origins: %Schema{
          type: :array,
          minItems: 1,
          maxItems: 16,
          items: %Schema{type: :string, format: :uri},
          description:
            "Required for earnings_updates material acquisition. 1-16 exact HTTP(S) origins (including non-default ports) permitted for material requests and redirects; paths other than /, queries, fragments, and credentials are rejected."
        },
        html_selector: %Schema{
          type: :string,
          minLength: 1,
          description:
            "Optional CSS selector matching exactly one element for the detected item's HTML body on this source."
        },
        material_identity_ignore_query_params: %Schema{
          type: :array,
          items: %Schema{type: :string, minLength: 1},
          description:
            "Optional non-empty query parameter names excluded when comparing material identity; affects identity comparison only, not fetching or provenance."
        },
        material_identity_ignore_fragment: %Schema{
          type: :boolean,
          default: false,
          description:
            "When true, excludes URL fragments from material identity comparison; affects identity comparison only, not fetching or provenance."
        },
        route: %Schema{
          type: :string,
          description: "Optional operator label for an RSSHub or relay route."
        }
      }
    })
  end

  defmodule CreateSourceAttributes do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "CreateSourceAttributes",
      type: :object,
      properties: %{
        ingestion_mode: %Schema{
          type: :string,
          enum: ["document", "earnings_updates"],
          default: "document",
          description:
            "Ingestion pipeline mode. 'document' indexes feed items directly; 'earnings_updates' tracks item baselines and acquires associated HTML/PDF materials."
        },
        earnings_issuer_id: %Schema{
          type: :string,
          format: :uuid,
          nullable: true,
          description:
            "Optional registered issuer UUID from /api/targets for PDF publication. For earnings_updates sources, include this field in POST /api/sources creation requests to arm first-poll initial PDF publication of the first feed item; setting or changing it later via PATCH/PUT does not arm initial PDF publication. Omit or set to null to leave unbound."
        },
        feed_format: %Schema{
          type: :string,
          enum: ["rss_2_0", "atom", "rss_1_0", "unknown"],
          default: "unknown",
          description:
            "Independent feed serialization format classification; defaults to unknown."
        },
        acquisition_kind: %Schema{
          type: :string,
          enum: ["direct", "conversion_service", "rsshub", "unknown"],
          default: "unknown",
          description:
            "Independent feed acquisition classification; defaults to unknown. Using rsshub does not imply publisher authority."
        },
        publisher_authority: %Schema{
          type: :string,
          enum: ["official", "third_party", "unknown"],
          default: "unknown",
          description: "Independent publisher authority classification; defaults to unknown."
        },
        original_feed_url: %Schema{
          type: :string,
          format: :uri,
          nullable: true,
          description:
            "Optional upstream publisher feed URL (absolute HTTP(S) URL without embedded credentials)."
        },
        acquisition_metadata: AcquisitionMetadata,
        endpoint_url: %Schema{
          type: :string,
          format: :uri,
          description: "Unique absolute HTTP(S) feed URL to poll without embedded credentials."
        },
        title: %Schema{
          type: :string,
          maxLength: 1_000,
          nullable: true,
          description: "Optional human-readable source label (max 1,000 characters)."
        },
        enabled: %Schema{
          type: :boolean,
          default: true,
          description:
            "Whether scheduled polling is active. Enabled sources are immediately due upon creation; set false while reviewing publisher terms and acquisition_metadata."
        },
        poll_interval_seconds: %Schema{
          type: :integer,
          minimum: 1,
          description: "Positive polling interval in seconds."
        },
        metadata: %Schema{
          type: :object,
          additionalProperties: true,
          description:
            "Optional bounded JSON metadata (max 16,384 encoded bytes; credential keys authorization, cookie, password, and token are rejected)."
        }
      },
      required: [:endpoint_url, :poll_interval_seconds]
    })
  end

  defmodule SourceAttributes do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "SourceAttributes",
      type: :object,
      properties: %{
        ingestion_mode: %Schema{
          type: :string,
          enum: ["document", "earnings_updates"],
          description:
            "Ingestion pipeline mode. Changing ingestion_mode transactionally clears feed_baselined_at, fingerprints, and conditional validators without repeating initial PDF publication."
        },
        earnings_issuer_id: %Schema{
          type: :string,
          format: :uuid,
          nullable: true,
          description:
            "Optional registered issuer UUID from /api/targets for PDF publication. Adding or changing this field via PATCH/PUT updates future updates without arming first-poll initial PDF publication (which requires inclusion at POST /api/sources creation). Set to null to remove the binding."
        },
        feed_format: %Schema{
          type: :string,
          enum: ["rss_2_0", "atom", "rss_1_0", "unknown"],
          description: "Independent feed serialization format classification."
        },
        acquisition_kind: %Schema{
          type: :string,
          enum: ["direct", "conversion_service", "rsshub", "unknown"],
          description: "Independent feed acquisition classification."
        },
        publisher_authority: %Schema{
          type: :string,
          enum: ["official", "third_party", "unknown"],
          description: "Independent publisher authority classification."
        },
        original_feed_url: %Schema{
          type: :string,
          format: :uri,
          nullable: true,
          description:
            "Optional upstream publisher feed URL (absolute HTTP(S) URL without embedded credentials)."
        },
        acquisition_metadata: AcquisitionMetadata,
        endpoint_url: %Schema{
          type: :string,
          format: :uri,
          description:
            "Unique absolute HTTP(S) feed URL to poll without embedded credentials. Changing endpoint_url transactionally clears feed_baselined_at, fingerprints, and conditional validators without repeating initial PDF publication."
        },
        title: %Schema{
          type: :string,
          maxLength: 1_000,
          nullable: true,
          description: "Optional human-readable source label (max 1,000 characters)."
        },
        enabled: %Schema{
          type: :boolean,
          description: "Whether scheduled polling is active."
        },
        poll_interval_seconds: %Schema{
          type: :integer,
          minimum: 1,
          description: "Positive polling interval in seconds."
        },
        metadata: %Schema{
          type: :object,
          additionalProperties: true,
          description:
            "Optional bounded JSON metadata (max 16,384 encoded bytes; credential keys authorization, cookie, password, and token are rejected)."
        }
      }
    })
  end

  defmodule CreateSourceRequest do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "CreateSourceRequest",
      type: :object,
      properties: %{source: CreateSourceAttributes},
      required: [:source]
    })
  end

  defmodule UpdateSourceRequest do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "UpdateSourceRequest",
      type: :object,
      properties: %{source: SourceAttributes},
      required: [:source]
    })
  end

  defmodule Source do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "Source",
      type: :object,
      properties: %{
        id: %Schema{type: :string, format: :uuid, readOnly: true},
        ingestion_mode: %Schema{
          type: :string,
          enum: ["document", "earnings_updates"],
          description: "Configured ingestion pipeline mode."
        },
        earnings_issuer_id: %Schema{
          type: :string,
          format: :uuid,
          nullable: true,
          description:
            "Registered issuer UUID from /api/targets for PDF publication, or null when unbound."
        },
        feed_format: %Schema{
          type: :string,
          enum: ["rss_2_0", "atom", "rss_1_0", "unknown"],
          description: "Independent feed serialization format classification."
        },
        acquisition_kind: %Schema{
          type: :string,
          enum: ["direct", "conversion_service", "rsshub", "unknown"],
          description: "Independent feed acquisition classification."
        },
        publisher_authority: %Schema{
          type: :string,
          enum: ["official", "third_party", "unknown"],
          description: "Independent publisher authority classification."
        },
        original_feed_url: %Schema{
          type: :string,
          format: :uri,
          nullable: true,
          description: "Optional upstream publisher feed URL without embedded credentials."
        },
        acquisition_metadata: AcquisitionMetadata,
        endpoint_url: %Schema{
          type: :string,
          format: :uri,
          description: "Unique absolute HTTP(S) feed URL polled by the scheduler."
        },
        title: %Schema{
          type: :string,
          nullable: true,
          description: "Optional human-readable source label."
        },
        enabled: %Schema{
          type: :boolean,
          description: "Whether scheduled polling is active."
        },
        poll_interval_seconds: %Schema{
          type: :integer,
          minimum: 1,
          description: "Positive polling interval in seconds."
        },
        next_fetch_at: %Schema{
          type: :string,
          format: :"date-time",
          readOnly: true,
          description: "Next scheduled poll timestamp."
        },
        feed_baselined_at: %Schema{
          type: :string,
          format: :"date-time",
          nullable: true,
          readOnly: true,
          description:
            "Read-only timestamp set on the first complete successful earnings_updates poll; cleared when ingestion_mode or endpoint_url changes."
        },
        last_attempt_at: %Schema{
          type: :string,
          format: :"date-time",
          nullable: true,
          readOnly: true,
          description: "Timestamp of the most recent poll attempt."
        },
        last_success_at: %Schema{
          type: :string,
          format: :"date-time",
          nullable: true,
          readOnly: true,
          description: "Timestamp of the most recent successful poll."
        },
        last_error: %Schema{
          type: :string,
          maxLength: 8_192,
          nullable: true,
          readOnly: true,
          description:
            "Last failure summary in document mode; remains null in earnings_updates mode where sanitized diagnostics go to Sentry."
        },
        failure_count: %Schema{
          type: :integer,
          minimum: 0,
          readOnly: true,
          description: "Consecutive poll failure counter."
        }
      },
      required: [
        :id,
        :ingestion_mode,
        :feed_format,
        :acquisition_kind,
        :publisher_authority,
        :acquisition_metadata,
        :endpoint_url,
        :enabled,
        :poll_interval_seconds,
        :next_fetch_at,
        :failure_count
      ]
    })
  end

  defmodule SourceResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "SourceResponse",
      type: :object,
      properties: %{source: Source},
      required: [:source]
    })
  end

  defmodule SourcesResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "SourcesResponse",
      type: :object,
      properties: %{sources: %Schema{type: :array, items: Source}},
      required: [:sources]
    })
  end

  defmodule SearchResult do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "SearchResult",
      type: :object,
      properties: %{
        id: %Schema{type: :string, format: :uuid},
        title: %Schema{type: :string, nullable: true},
        canonical_url: %Schema{type: :string, format: :uri, nullable: true},
        published_at: %Schema{type: :string, format: :"date-time", nullable: true},
        excerpt: %Schema{type: :string, maxLength: 300},
        provenance_url: %Schema{
          type: :string,
          description:
            "Relative API path to inspect provenance (and original_id / revisions for feed_material results)."
        },
        resource_type: %Schema{
          type: :string,
          enum: ["document", "earnings_release", "feed_material"],
          description:
            "Originating resource class: feed document, confirmed earnings release, or earnings_updates feed material."
        },
        original_id: %Schema{
          type: :string,
          format: :uuid,
          nullable: true,
          description:
            "Retained PDF original UUID readable through GET /api/earnings/originals/{id}, when present."
        },
        extraction_id: %Schema{
          type: :integer,
          nullable: true,
          description: "Extraction attempt ID for earnings_release results, when present."
        },
        stale: %Schema{
          type: :boolean,
          description:
            "True when an earnings_release falls back to an older successful extraction while a newer original is pending or failed."
        },
        search_mode: %Schema{
          type: :string,
          enum: ["full_text", "substring"],
          description:
            "Matching mode used for the entry ('substring' when a full-text search vector exceeds PostgreSQL's size limit)."
        }
      },
      required: [:id, :excerpt, :provenance_url]
    })
  end

  defmodule FeedMaterial do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "FeedMaterial",
      type: :object,
      description:
        "Extracted text, sanitized URLs, navigable provenance, retained PDF reference, and revision chain link for an acquired feed material.",
      properties: %{
        id: %Schema{type: :string, format: :uuid, description: "Feed material UUID."},
        kind: %Schema{
          type: :string,
          enum: ["html", "pdf"],
          description: "Acquired material kind ('html' or 'pdf')."
        },
        text: %Schema{
          type: :string,
          nullable: true,
          description: "Extracted plain text when extraction succeeded, or null."
        },
        original_id: %Schema{
          type: :string,
          format: :uuid,
          nullable: true,
          description:
            "Retained PDF original UUID readable through GET /api/earnings/originals/{id}, or null for HTML materials."
        },
        previous_revision_id: %Schema{
          type: :string,
          format: :uuid,
          nullable: true,
          description:
            "Prior indexed material UUID for the same material identity, allowing explicit revision traversal."
        },
        acquired_at: %Schema{
          type: :string,
          format: :"date-time",
          description: "Timestamp when the material was acquired."
        },
        content_hash: %Schema{
          type: :string,
          pattern: "^[0-9a-f]{64}$",
          description: "Lowercase SHA-256 hex digest of the acquired payload or extracted text."
        },
        requested_url: %Schema{
          type: :string,
          format: :uri,
          maxLength: 8_192,
          description: "Sanitized URL originally requested for this material."
        },
        final_url: %Schema{
          type: :string,
          format: :uri,
          maxLength: 8_192,
          description: "Sanitized final URL after following permitted redirects."
        },
        provenance: %Schema{
          type: :object,
          additionalProperties: true,
          description:
            "Sanitized association metadata, navigable references, and extractor marker."
        }
      },
      required: [
        :id,
        :kind,
        :text,
        :original_id,
        :previous_revision_id,
        :acquired_at,
        :content_hash,
        :requested_url,
        :final_url,
        :provenance
      ]
    })
  end

  defmodule FeedMaterialResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "FeedMaterialResponse",
      type: :object,
      properties: %{material: FeedMaterial},
      required: [:material]
    })
  end

  defmodule EarningsExtraction do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "EarningsExtraction",
      type: :object,
      nullable: true,
      properties: %{
        id: %Schema{type: :integer},
        original_id: %Schema{type: :string, format: :uuid},
        status: %Schema{type: :string, enum: ["pending", "succeeded", "failed"]},
        extraction_options: %Schema{
          type: :object,
          properties: %{
            timeout_ms: %Schema{type: :integer, minimum: 1, maximum: 30_000},
            max_output_bytes: %Schema{type: :integer, minimum: 1, maximum: 8_388_608}
          }
        },
        search_mode: %Schema{type: :string, enum: ["none", "full_text", "substring"]},
        failure_reason: %Schema{type: :string, nullable: true},
        text: %Schema{type: :string, nullable: true},
        extractor: %Schema{type: :string},
        extractor_version: %Schema{type: :string},
        inserted_at: %Schema{type: :string, format: :"date-time"},
        finished_at: %Schema{type: :string, format: :"date-time", nullable: true}
      },
      required: [
        :id,
        :original_id,
        :status,
        :extraction_options,
        :extractor,
        :extractor_version
      ]
    })
  end

  defmodule EarningsReleaseResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "EarningsReleaseResponse",
      type: :object,
      properties: %{
        release: %Schema{
          type: :object,
          properties: %{
            id: %Schema{type: :string, format: :uuid},
            issuer_code: %Schema{type: :string},
            fiscal_year_end: %Schema{type: :string, format: :date},
            period: %Schema{type: :string},
            category: %Schema{type: :string}
          },
          required: [:id, :issuer_code, :fiscal_year_end, :period, :category]
        },
        extraction: EarningsExtraction,
        latest_attempt: EarningsExtraction,
        latest_original_id: %Schema{type: :string, format: :uuid, nullable: true},
        stale: %Schema{type: :boolean}
      },
      required: [:release, :extraction, :latest_attempt, :latest_original_id, :stale]
    })
  end

  defmodule SearchResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "SearchResponse",
      type: :object,
      properties: %{
        results: %Schema{type: :array, items: SearchResult},
        full_text_complete: %Schema{
          type: :boolean,
          description:
            "False when any eligible earnings text in the snapshot lacks a PostgreSQL full-text vector and uses substring matching instead."
        }
      },
      required: [:results, :full_text_complete]
    })
  end

  defmodule Document do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "Document",
      type: :object,
      properties: %{
        id: %Schema{type: :string, format: :uuid},
        title: %Schema{type: :string, nullable: true},
        canonical_url: %Schema{type: :string, format: :uri, nullable: true},
        content: %Schema{type: :string},
        author: %Schema{type: :string, nullable: true},
        published_at: %Schema{type: :string, format: :"date-time", nullable: true},
        metadata: %Schema{type: :object},
        sources: %Schema{type: :array, items: LensWeb.ApiSchemas.SourceProvenance},
        provenance_url: %Schema{type: :string}
      },
      required: [:id, :content, :metadata, :sources, :provenance_url]
    })
  end

  defmodule ObservationProvenance do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "ObservationProvenance",
      type: :object,
      properties: %{
        id: %Schema{type: :string, format: :uuid},
        source_id: %Schema{type: :string, format: :uuid},
        observed_at: %Schema{type: :string, format: :"date-time"},
        content_hash: %Schema{type: :string},
        entry_url: %Schema{type: :string, format: :uri, nullable: true},
        primary_source_url: %Schema{type: :string, format: :uri, nullable: true},
        feed_format: %Schema{type: :string, enum: ["rss_2_0", "atom", "rss_1_0", "unknown"]},
        acquisition_kind: %Schema{
          type: :string,
          enum: ["direct", "conversion_service", "rsshub", "unknown"]
        },
        publisher_authority: %Schema{
          type: :string,
          enum: ["official", "third_party", "unknown"]
        },
        acquisition_metadata_snapshot: AcquisitionMetadata,
        reported_published_at: %Schema{type: :string, format: :"date-time", nullable: true}
      },
      required: [
        :id,
        :source_id,
        :observed_at,
        :content_hash,
        :feed_format,
        :acquisition_kind,
        :publisher_authority,
        :acquisition_metadata_snapshot
      ]
    })
  end

  defmodule DocumentProvenanceResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "DocumentProvenanceResponse",
      type: :object,
      properties: %{
        observations: %Schema{
          type: :array,
          items: ObservationProvenance
        }
      },
      required: [:observations]
    })
  end

  defmodule SourceProvenance do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "SourceProvenance",
      type: :object,
      properties: %{
        id: %Schema{type: :string, format: :uuid},
        feed_format: %Schema{type: :string, enum: ["rss_2_0", "atom", "rss_1_0", "unknown"]},
        acquisition_kind: %Schema{
          type: :string,
          enum: ["direct", "conversion_service", "rsshub", "unknown"]
        },
        publisher_authority: %Schema{type: :string, enum: ["official", "third_party", "unknown"]},
        original_feed_url: %Schema{type: :string, format: :uri, nullable: true},
        acquisition_metadata: AcquisitionMetadata,
        endpoint_url: %Schema{type: :string, format: :uri},
        observed_at: %Schema{type: :string, format: :"date-time"}
      },
      required: [
        :id,
        :feed_format,
        :acquisition_kind,
        :publisher_authority,
        :endpoint_url,
        :observed_at
      ]
    })
  end

  defmodule DocumentResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "DocumentResponse",
      type: :object,
      properties: %{document: Document},
      required: [:document]
    })
  end

  defmodule TargetAttributes do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "TargetAttributes",
      type: :object,
      properties: %{
        security_code: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 50,
          pattern: "\\S",
          description: "Unique non-blank issuer or security code (1-50 codepoints)."
        },
        market: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 100,
          pattern: "\\S",
          description: "Non-blank listing market name (1-100 codepoints)."
        },
        display_name: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 255,
          pattern: "\\S",
          description: "Non-blank display name used in generated labels (1-255 codepoints)."
        },
        sector: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 100,
          pattern: "\\S",
          description: "Non-blank sector label (1-100 codepoints)."
        },
        tags: %Schema{
          type: :array,
          maxItems: 10,
          items: %Schema{type: :string, maxLength: 50},
          description: "Optional list of up to 10 tags (each max 50 codepoints)."
        },
        active: %Schema{
          type: :boolean,
          description: "Whether the target is active for operator workflows."
        },
        source_reference: %Schema{
          type: :string,
          maxLength: 1000,
          nullable: true,
          description: "Optional operator reference note or URL (max 1,000 codepoints)."
        },
        verified_at: %Schema{
          type: :string,
          format: :"date-time",
          nullable: true,
          description: "Optional UTC timestamp of manual target verification."
        }
      }
    })
  end

  defmodule CreateTargetAttributes do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "CreateTargetAttributes",
      type: :object,
      properties: %{
        security_code: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 50,
          pattern: "\\S",
          description: "Unique non-blank issuer or security code (1-50 codepoints)."
        },
        market: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 100,
          pattern: "\\S",
          description: "Non-blank listing market name (1-100 codepoints)."
        },
        display_name: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 255,
          pattern: "\\S",
          description: "Non-blank display name used in generated labels (1-255 codepoints)."
        },
        sector: %Schema{
          type: :string,
          minLength: 1,
          maxLength: 100,
          pattern: "\\S",
          description: "Non-blank sector label (1-100 codepoints)."
        },
        tags: %Schema{
          type: :array,
          maxItems: 10,
          items: %Schema{type: :string, maxLength: 50},
          description: "Optional list of up to 10 tags (each max 50 codepoints)."
        },
        active: %Schema{
          type: :boolean,
          default: true,
          description: "Whether the target is active upon creation; defaults to true."
        },
        source_reference: %Schema{
          type: :string,
          maxLength: 1000,
          nullable: true,
          description: "Optional operator reference note or URL (max 1,000 codepoints)."
        },
        verified_at: %Schema{
          type: :string,
          format: :"date-time",
          nullable: true,
          description: "Optional UTC timestamp of manual target verification."
        }
      },
      required: [:security_code, :market, :display_name, :sector]
    })
  end

  defmodule CreateTargetRequest do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "CreateTargetRequest",
      type: :object,
      properties: %{target: CreateTargetAttributes},
      required: [:target]
    })
  end

  defmodule UpdateTargetRequest do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "UpdateTargetRequest",
      type: :object,
      properties: %{target: TargetAttributes},
      required: [:target]
    })
  end

  defmodule Target do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "Target",
      type: :object,
      properties: %{
        id: %Schema{type: :string, format: :uuid, readOnly: true},
        security_code: %Schema{
          type: :string,
          description: "Unique non-blank issuer or security code."
        },
        market: %Schema{type: :string, description: "Listing market name."},
        display_name: %Schema{type: :string, description: "Operator display name."},
        sector: %Schema{type: :string, description: "Sector label."},
        tags: %Schema{
          type: :array,
          items: %Schema{type: :string},
          description: "Operator classification tags."
        },
        active: %Schema{type: :boolean, description: "Whether the target is active."},
        source_reference: %Schema{
          type: :string,
          maxLength: 1000,
          nullable: true,
          description: "Optional operator reference note or URL."
        },
        verified_at: %Schema{
          type: :string,
          format: :"date-time",
          nullable: true,
          description: "Optional UTC timestamp of manual verification."
        }
      },
      required: [:id, :security_code, :market, :display_name, :sector, :tags, :active]
    })
  end

  defmodule TargetResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "TargetResponse",
      type: :object,
      properties: %{target: Target},
      required: [:target]
    })
  end

  defmodule TargetsResponse do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "TargetsResponse",
      type: :object,
      properties: %{targets: %Schema{type: :array, items: Target}},
      required: [:targets]
    })
  end
end
