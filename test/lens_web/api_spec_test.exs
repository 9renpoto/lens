defmodule LensWeb.ApiSpecTest do
  use ExUnit.Case, async: true

  test "listing-source operations are absent from the router and OpenAPI" do
    document = LensWeb.ApiSpec.spec() |> Jason.encode!() |> Jason.decode!()

    refute Enum.any?(Map.keys(document["paths"]), &String.contains?(&1, "/earnings-sources"))

    refute Enum.any?(
             Map.keys(document["components"]["schemas"]),
             &String.contains?(&1, "EarningsSource")
           )

    base = "/api/targets/#{Ecto.UUID.generate()}/earnings-sources"

    for {method, path} <- [
          {"GET", base},
          {"POST", base},
          {"GET", base <> "/id"},
          {"PATCH", base <> "/id"}
        ] do
      assert Phoenix.Router.route_info(LensWeb.Router, method, path, "localhost") == :error
    end
  end

  test "historical membership is absent from target routes and OpenAPI" do
    document = LensWeb.ApiSpec.spec() |> Jason.encode!() |> Jason.decode!()
    paths = document["paths"]
    schemas = document["components"]["schemas"]

    refute Map.has_key?(paths, "/api/targets/{target_id}/memberships")
    refute Map.has_key?(paths, "/api/targets/{target_id}/memberships/{id}")
    refute Enum.any?(Map.keys(schemas), &String.contains?(&1, "Membership"))
    refute Map.has_key?(schemas["Target"]["properties"], "memberships")

    parameters = paths["/api/targets"]["get"]["parameters"] || []
    refute Enum.any?(parameters, &(&1["name"] == "as_of"))

    base = "/api/targets/#{Ecto.UUID.generate()}/memberships"

    for {method, path} <- [{"GET", base}, {"POST", base}, {"PATCH", base <> "/id"}] do
      assert Phoenix.Router.route_info(LensWeb.Router, method, path, "localhost") == :error
    end
  end

  test "original retrieval remains documented without retired work operations or schemas" do
    document = LensWeb.ApiSpec.spec() |> Jason.encode!() |> Jason.decode!()
    paths = document["paths"]
    refute Map.has_key?(paths, "/api/earnings/storage-work")
    refute Map.has_key?(paths, "/api/earnings/storage-work/{id}")

    refute Enum.any?(
             Map.keys(document["components"]["schemas"]),
             &String.contains?(&1, "StorageWork")
           )

    original = paths["/api/earnings/originals/{id}"]["get"]

    assert original["responses"]["200"]["content"]["application/pdf"]["schema"]["format"] ==
             "binary"

    assert original["responses"]["503"]["content"]["application/json"]
  end

  test "describes every public JSON API operation" do
    document =
      LensWeb.ApiSpec.spec()
      |> Jason.encode!()
      |> Jason.decode!()

    assert document["openapi"] == "3.0.3"

    assert document["paths"]["/api/health"]["get"]["operationId"] ==
             "LensWeb.HealthController.show"

    assert document["paths"]["/api/ready"]["get"]["operationId"] ==
             "LensWeb.HealthController.ready"

    assert document["paths"]["/api/sources"]["get"]["operationId"] ==
             "LensWeb.SourceController.index"

    assert document["paths"]["/api/sources"]["post"]["operationId"] ==
             "LensWeb.SourceController.create"

    assert document["paths"]["/api/sources/{id}"]["get"]["operationId"] ==
             "LensWeb.SourceController.show"

    assert document["paths"]["/api/sources/{id}"]["patch"]["operationId"] ==
             "LensWeb.SourceController.update"

    assert document["paths"]["/api/sources/{id}"]["put"]["operationId"] ==
             "LensWeb.SourceController.replace"

    assert document["paths"]["/api/search"]["get"]["operationId"] ==
             "LensWeb.SearchController.index"

    assert document["paths"]["/api/documents/{id}"]["get"]["operationId"] ==
             "LensWeb.SearchController.show_document"

    assert document["paths"]["/api/documents/{id}/provenance"]["get"]["operationId"] ==
             "LensWeb.SearchController.show_provenance"
  end

  test "documents source schemas, defaults, constraints, and acquisition_metadata" do
    document =
      LensWeb.ApiSpec.spec()
      |> Jason.encode!()
      |> Jason.decode!()

    schemas = document["components"]["schemas"]

    assert schemas["CreateSourceRequest"]["required"] == ["source"]

    assert schemas["CreateSourceRequest"]["properties"]["source"]["$ref"] ==
             "#/components/schemas/CreateSourceAttributes"

    assert schemas["UpdateSourceRequest"]["required"] == ["source"]

    assert schemas["UpdateSourceRequest"]["properties"]["source"]["$ref"] ==
             "#/components/schemas/SourceAttributes"

    create_attrs = schemas["CreateSourceAttributes"]
    assert Enum.sort(create_attrs["required"]) == ["endpoint_url", "poll_interval_seconds"]

    assert create_attrs["properties"]["ingestion_mode"]["default"] == "document"
    assert create_attrs["properties"]["feed_format"]["default"] == "unknown"
    assert create_attrs["properties"]["acquisition_kind"]["default"] == "unknown"
    assert create_attrs["properties"]["publisher_authority"]["default"] == "unknown"
    assert create_attrs["properties"]["enabled"]["default"] == true

    assert create_attrs["properties"]["earnings_issuer_id"]["description"] =~ "POST /api/sources"
    assert create_attrs["properties"]["earnings_issuer_id"]["description"] =~ "PATCH"

    assert create_attrs["properties"]["acquisition_metadata"]["$ref"] ==
             "#/components/schemas/AcquisitionMetadata"

    update_attrs = schemas["SourceAttributes"]
    refute Map.has_key?(update_attrs, "required")

    for field <- ~w(ingestion_mode feed_format acquisition_kind publisher_authority enabled) do
      refute Map.has_key?(update_attrs["properties"][field], "default")
    end

    assert update_attrs["properties"]["earnings_issuer_id"]["description"] =~ "PATCH"

    assert update_attrs["properties"]["acquisition_metadata"]["$ref"] ==
             "#/components/schemas/AcquisitionMetadata"

    acq_meta = schemas["AcquisitionMetadata"]
    assert acq_meta["additionalProperties"] == true
    assert is_binary(acq_meta["description"]) and acq_meta["description"] != ""

    acq_props = acq_meta["properties"]
    assert acq_props["material_origins"]["type"] == "array"
    assert acq_props["material_origins"]["minItems"] == 1
    assert acq_props["material_origins"]["maxItems"] == 16
    assert acq_props["material_origins"]["items"]["format"] == "uri"
    assert is_binary(acq_props["material_origins"]["description"])

    assert acq_props["html_selector"]["type"] == "string"
    assert acq_props["html_selector"]["minLength"] == 1
    assert is_binary(acq_props["html_selector"]["description"])

    assert acq_props["material_identity_ignore_query_params"]["type"] == "array"
    assert acq_props["material_identity_ignore_query_params"]["items"]["type"] == "string"
    assert acq_props["material_identity_ignore_query_params"]["items"]["minLength"] == 1
    assert is_binary(acq_props["material_identity_ignore_query_params"]["description"])

    assert acq_props["material_identity_ignore_fragment"]["type"] == "boolean"
    assert acq_props["material_identity_ignore_fragment"]["default"] == false
    assert is_binary(acq_props["material_identity_ignore_fragment"]["description"])

    assert acq_props["route"]["type"] == "string"
    assert is_binary(acq_props["route"]["description"])

    source_schema = schemas["Source"]
    assert source_schema["properties"]["feed_baselined_at"]["readOnly"] == true
    assert "ingestion_mode" in source_schema["required"]
    assert "acquisition_metadata" in source_schema["required"]

    for field <- ~w(ingestion_mode feed_baselined_at last_error endpoint_url acquisition_metadata) do
      field_schema = source_schema["properties"][field]

      assert is_binary(field_schema["description"]) or
               field_schema["$ref"] == "#/components/schemas/AcquisitionMetadata"
    end

    assert document["paths"]["/api/sources"]["post"]["description"] =~ "earnings_issuer_id"
    assert document["paths"]["/api/sources/{id}"]["patch"]["description"] =~ "earnings_issuer_id"
    assert document["paths"]["/api/sources/{id}"]["put"]["description"] =~ "earnings_issuer_id"
  end

  test "documents feed_material and search response schemas and endpoint descriptions" do
    document =
      LensWeb.ApiSpec.spec()
      |> Jason.encode!()
      |> Jason.decode!()

    schemas = document["components"]["schemas"]
    feed_material = schemas["FeedMaterial"]
    assert is_map(feed_material)
    assert is_map(schemas["FeedMaterialResponse"])

    assert document["paths"]["/api/feed-materials/{id}"]["get"]["responses"]["200"]["content"][
             "application/json"
           ]["schema"]["$ref"] == "#/components/schemas/FeedMaterialResponse"

    assert is_binary(document["paths"]["/api/feed-materials/{id}"]["get"]["description"])
    assert is_binary(document["paths"]["/api/search"]["get"]["description"])

    fm_props = feed_material["properties"]
    assert fm_props["kind"]["enum"] == ["html", "pdf"]
    assert fm_props["content_hash"]["pattern"] == "^[0-9a-f]{64}$"
    assert fm_props["text"]["nullable"] == true
    assert fm_props["original_id"]["nullable"] == true
    assert fm_props["previous_revision_id"]["nullable"] == true

    assert Enum.sort(feed_material["required"]) ==
             Enum.sort([
               "id",
               "kind",
               "text",
               "original_id",
               "previous_revision_id",
               "acquired_at",
               "content_hash",
               "requested_url",
               "final_url",
               "provenance"
             ])

    for field <- ~w(resource_type provenance_url search_mode stale) do
      assert is_binary(schemas["SearchResult"]["properties"][field]["description"])
    end

    assert is_binary(schemas["SearchResponse"]["properties"]["full_text_complete"]["description"])
  end
end
