## MODIFIED Requirements

### Requirement: The iOS app SHALL provide local analysis history browsing
The iOS app SHALL provide a local analysis history experience that allows users to browse previously stored analysis results without requiring a backend history API. History list cards SHALL display the training weight when present and SHALL omit the weight area entirely when the value is absent.

#### Scenario: User opens history list
- **WHEN** the user navigates to the history screen
- **THEN** the app displays locally stored analysis history records

#### Scenario: User opens a history item
- **WHEN** the user selects a history record
- **THEN** the app displays that record's details using the result presentation flow

#### Scenario: History card displays weight when present
- **WHEN** a history record has a non-null `weight_kg` value
- **THEN** the history list card displays the weight converted to the user's preferred unit

#### Scenario: History card hides weight area when absent
- **WHEN** a history record has no `weight_kg` value
- **THEN** the history list card does not render a weight area or placeholder

## ADDED Requirements

### Requirement: The history detail screen SHALL allow users to edit the training weight
The history detail screen SHALL provide an edit entry point for the training weight field so users can add or modify the weight value on any locally stored analysis record. Weight edits SHALL be local-only and SHALL not trigger a re-analysis or backend call.

#### Scenario: User adds weight to a record that has none
- **WHEN** the user taps the edit weight entry on a history detail with no weight value
- **THEN** a weight input UI appears and the user can enter a value and confirm

#### Scenario: User modifies an existing weight value
- **WHEN** the user taps the edit weight entry on a history detail that already has a weight value
- **THEN** a weight input UI pre-filled with the current value appears and the user can modify and confirm

#### Scenario: User confirms weight edit
- **WHEN** the user confirms the new weight value
- **THEN** the local history record is updated and the detail screen reflects the new value in the user's preferred unit
