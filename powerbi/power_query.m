// 1) Manage Parameters > New: DataFolder (Text) = full path of powerbi/processed_powerbi_data ending with \
// 2) For each block: New Source > Blank Query > Advanced Editor, paste, name the query as in the header.

// ===== DimOccupationGroup =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimOccupationGroup.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"major_group_code", type text}, {"major_group", type text}}, "en-US")
in
    Typed

// ===== DimOccupation =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimOccupation.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"occupation_key", Int64.Type}, {"occupation_code", type text}, {"occupation_title", type text}, {"major_group_code", type text}, {"data_source", type text}}, "en-US")
in
    Typed

// ===== DimCapability =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimCapability.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"capability_key", Int64.Type}, {"capability_code", type text}, {"capability_name", type text}}, "en-US")
in
    Typed

// ===== FactAICapabilityExposure =====
let
    Source = Csv.Document(File.Contents(DataFolder & "FactAICapabilityExposure.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"occupation_key", Int64.Type}, {"capability_key", Int64.Type}, {"capability_gap", type number}, {"capability_demand", type number}}, "en-US")
in
    Typed

// ===== DimCluster =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimCluster.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"cluster_id", Int64.Type}, {"cluster_name", type text}}, "en-US")
in
    Typed

// ===== FactOccupationalClusters =====
let
    Source = Csv.Document(File.Contents(DataFolder & "FactOccupationalClusters.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"occupation_key", Int64.Type}, {"cluster_id", Int64.Type}, {"gap_total", type number}, {"exposure_reversed", type number}, {"pc1", type number}, {"pc2", type number}}, "en-US")
in
    Typed

// ===== DimIscoOccupation =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimIscoOccupation.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"isco_key", Int64.Type}, {"isco_code", type text}, {"occupation_title", type text}, {"major_group", type text}}, "en-US")
in
    Typed

// ===== DimGradient =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimGradient.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"gradient_key", Int64.Type}, {"gradient_name", type text}}, "en-US")
in
    Typed

// ===== FactGenAIOccupation =====
let
    Source = Csv.Document(File.Contents(DataFolder & "FactGenAIOccupation.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"isco_key", Int64.Type}, {"gradient_key", Int64.Type}, {"mean_score", type number}, {"sd_score", type number}, {"task_count", Int64.Type}}, "en-US")
in
    Typed

// ===== FactGenAITask =====
let
    Source = Csv.Document(File.Contents(DataFolder & "FactGenAITask.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"isco_key", Int64.Type}, {"task_id", Int64.Type}, {"genai_score", type number}, {"score_source", type text}, {"task_text", type text}}, "en-US")
in
    Typed

// ===== DimCountry =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimCountry.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"country_key", Int64.Type}, {"area_identifier", type text}, {"country_name", type text}, {"is_aggregate", Int64.Type}}, "en-US")
in
    Typed

// ===== DimGender =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimGender.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"gender_key", Int64.Type}, {"sex", type text}}, "en-US")
in
    Typed

// ===== DimExposure =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimExposure.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"exposure_key", Int64.Type}, {"exposure_identifier", type text}, {"exposure_name", type text}, {"is_total_exposure", Int64.Type}}, "en-US")
in
    Typed

// ===== DimDate =====
let
    Source = Csv.Document(File.Contents(DataFolder & "DimDate.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"date_key", Int64.Type}, {"year", Int64.Type}}, "en-US")
in
    Typed

// ===== FactEmploymentExposure =====
let
    Source = Csv.Document(File.Contents(DataFolder & "FactEmploymentExposure.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source),
    Typed = Table.TransformColumnTypes(Headers, {{"country_key", Int64.Type}, {"gender_key", Int64.Type}, {"exposure_key", Int64.Type}, {"date_key", Int64.Type}, {"employment_thousands", type number}, {"obs_status", type text}, {"survey_source", type text}, {"is_latest", Int64.Type}}, "en-US")
in
    Typed
