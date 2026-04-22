## MODIFIED Requirements

### Requirement: Backend SHALL expose stable MVP analysis APIs
The system SHALL expose stable HTTP APIs for video upload, analysis submission, quota retrieval, and subscription activation that match the documented request and response structures used by the iOS client. The analysis submission request SHALL accept an optional `weight_kg` field, and the analysis response SHALL echo that value back when present.

#### Scenario: Client submits an analysis request with weight
- **WHEN** the iOS client submits a valid analysis request with an optional `weight_kg` field present
- **THEN** the backend accepts the field, persists it with the analysis record, and returns it in the response

#### Scenario: Client submits an analysis request without weight
- **WHEN** the iOS client submits a valid analysis request without a `weight_kg` field
- **THEN** the backend processes normally and the response omits the `weight_kg` field

#### Scenario: Client requests quota snapshot
- **WHEN** the iOS client calls the quota endpoint
- **THEN** the backend returns the current remaining quota snapshot and subscription state in the documented format
