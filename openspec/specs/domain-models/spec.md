# Spec: domain-models

## Purpose

定义 WinTrain MVP 的核心逻辑领域模型及其语义边界，不绑定具体数据库或本地持久化技术。
## Requirements
### Requirement: The system SHALL define stable logical models for core MVP entities
The system SHALL define logical models for device identity, analysis sessions, analysis results, subscriptions, and user-visible history records without binding those models to a specific storage technology. The `HistoryRecord` model SHALL include an optional `weight_kg` field to represent the training weight associated with a session.

#### Scenario: Analysis is represented in domain language
- **WHEN** product and engineering discuss one completed analysis
- **THEN** they can distinguish the session lifecycle object from the result payload object

#### Scenario: Storage implementation changes
- **WHEN** a storage implementation detail changes
- **THEN** the logical model semantics remain stable unless product behavior changes

### Requirement: User-visible history SHALL be modeled separately from raw processing state
The system SHALL represent user-facing history records as a distinct model from internal processing artifacts so local history can evolve without leaking backend internals into the UI. The history record model SHALL carry the optional `weight_kg` value received from the backend and SHALL allow local mutation of that field after initial population.

#### Scenario: Client renders history list
- **WHEN** the iOS app loads local history
- **THEN** it uses user-visible history records rather than backend processing internals

#### Scenario: Backend processing includes additional internal metadata
- **WHEN** the backend stores or logs internal analysis metadata
- **THEN** that metadata does not have to appear in the user-visible history model

#### Scenario: User edits weight on a local history record
- **WHEN** the user modifies the weight value on a history detail screen
- **THEN** the change is persisted to the local history record without affecting any backend state

### Requirement: The system SHALL persist unit preference at the device level
The system SHALL store the user's preferred weight display unit (kg or lb) as a device-level setting that survives app restarts and applies consistently across all weight-related UI.

#### Scenario: Unit preference is read on app launch
- **WHEN** the iOS app launches
- **THEN** it reads the stored unit preference and applies it to all weight input and display surfaces

