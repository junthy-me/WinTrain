# training-weight-input Specification

## Purpose
TBD - created by archiving change add-training-weight-input. Update Purpose after archive.
## Requirements
### Requirement: The iOS app SHALL allow users to optionally input training weight before recording
The iOS app SHALL display an optional weight input field on the recording guide screen so users can record the weight they intend to train with before starting the analysis session. The field SHALL be skippable without blocking the recording flow.

#### Scenario: User inputs weight before recording
- **WHEN** the user enters a weight value and proceeds to record
- **THEN** the weight value is attached to the subsequent analysis request

#### Scenario: User skips weight input
- **WHEN** the user proceeds to record without entering a weight value
- **THEN** the analysis request is submitted without a weight field and the flow proceeds normally

#### Scenario: User enters weight value
- **WHEN** the user taps the weight input field
- **THEN** a numeric keyboard appears and the user can enter a numeric value

### Requirement: The weight input SHALL support kg and lb unit selection
The weight input component SHALL allow users to toggle between kg and lb units. The selected unit SHALL persist as a device-level preference and be applied to all subsequent weight displays and inputs.

#### Scenario: User switches unit to lb
- **WHEN** the user selects lb as the unit in the weight input
- **THEN** the displayed value converts to lb and the unit preference is saved as lb

#### Scenario: User switches unit to kg
- **WHEN** the user selects kg as the unit in the weight input
- **THEN** the displayed value converts to kg and the unit preference is saved as kg

#### Scenario: Unit preference persists across sessions
- **WHEN** the user relaunches the app after selecting a unit preference
- **THEN** the weight input and all weight displays use the previously selected unit

