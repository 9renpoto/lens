defmodule LensWeb.SourceController do
  use LensWeb, :controller
  use OpenApiSpex.ControllerSpecs

  alias Lens.Content
  alias OpenApiSpex.Schema

  alias LensWeb.ApiSchemas.{
    CreateSourceRequest,
    ErrorResponse,
    SourceResponse,
    SourcesResponse,
    UpdateSourceRequest,
    ValidationErrorsResponse
  }

  tags(["Sources"])

  operation :index,
    summary: "List configured sources",
    responses: [ok: {"Configured sources", "application/json", SourcesResponse}]

  operation :show,
    summary: "Get a source",
    parameters: [id: [in: :path, required: true, schema: %Schema{type: :string, format: :uuid}]],
    responses: [
      ok: {"Configured source", "application/json", SourceResponse},
      not_found: {"Source not found", "application/json", ErrorResponse}
    ]

  operation :create,
    summary: "Create a source",
    description:
      "Creates a source. For earnings_updates sources, include earnings_issuer_id at creation to arm first-poll initial PDF publication of the first feed item.",
    request_body: {"Source configuration", "application/json", CreateSourceRequest},
    responses: [
      created: {"Created source", "application/json", SourceResponse},
      unprocessable_entity: {"Validation errors", "application/json", ValidationErrorsResponse}
    ]

  operation :update,
    summary: "Update a source",
    description:
      "Updates a source. Adding or changing earnings_issuer_id through PATCH does not arm initial PDF publication; changing ingestion_mode or endpoint_url resets the baseline without repeating initial PDF publication.",
    parameters: [id: [in: :path, required: true, schema: %Schema{type: :string, format: :uuid}]],
    request_body: {"Source changes", "application/json", UpdateSourceRequest},
    responses: [
      ok: {"Updated source", "application/json", SourceResponse},
      not_found: {"Source not found", "application/json", ErrorResponse},
      unprocessable_entity: {"Validation errors", "application/json", ValidationErrorsResponse}
    ]

  operation :replace,
    summary: "Replace a source configuration",
    description:
      "Replaces a source configuration. Adding or changing earnings_issuer_id through PUT does not arm initial PDF publication; changing ingestion_mode or endpoint_url resets the baseline without repeating initial PDF publication.",
    parameters: [id: [in: :path, required: true, schema: %Schema{type: :string, format: :uuid}]],
    request_body: {"Source configuration", "application/json", UpdateSourceRequest},
    responses: [
      ok: {"Updated source", "application/json", SourceResponse},
      not_found: {"Source not found", "application/json", ErrorResponse},
      unprocessable_entity: {"Validation errors", "application/json", ValidationErrorsResponse}
    ]

  def index(conn, _params),
    do: json(conn, %{sources: Enum.map(Content.list_sources(), &source_json/1)})

  def show(conn, %{"id" => id}) do
    case Content.fetch_source(id) do
      {:ok, source} -> json(conn, %{source: source_json(source)})
      :error -> not_found(conn)
    end
  end

  def create(conn, %{"source" => attrs}) do
    case Content.create_source(attrs) do
      {:ok, source} -> conn |> put_status(:created) |> json(%{source: source_json(source)})
      {:error, changeset} -> validation_error(conn, changeset)
    end
  end

  def update(conn, %{"id" => id, "source" => attrs}) do
    case Content.fetch_source(id) do
      {:ok, source} ->
        case Content.update_source(source, attrs) do
          {:ok, source} -> json(conn, %{source: source_json(source)})
          {:error, changeset} -> validation_error(conn, changeset)
        end

      :error ->
        not_found(conn)
    end
  end

  def replace(conn, params), do: update(conn, params)

  defp validation_error(conn, changeset) do
    conn |> put_status(:unprocessable_entity) |> json(%{errors: errors(changeset)})
  end

  defp not_found(conn), do: conn |> put_status(:not_found) |> json(%{error: "not_found"})

  defp source_json(source) do
    Map.take(source, [
      :id,
      :ingestion_mode,
      :earnings_issuer_id,
      :feed_baselined_at,
      :feed_format,
      :acquisition_kind,
      :publisher_authority,
      :original_feed_url,
      :acquisition_metadata,
      :endpoint_url,
      :title,
      :enabled,
      :poll_interval_seconds,
      :next_fetch_at,
      :last_attempt_at,
      :last_success_at,
      :last_error,
      :failure_count
    ])
  end

  defp errors(changeset),
    do: Ecto.Changeset.traverse_errors(changeset, fn {message, _} -> message end)
end
