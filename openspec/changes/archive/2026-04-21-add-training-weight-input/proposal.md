## Why

训练重量是影响动作质量的核心变量，目前历史记录中显示的重量是硬编码的示意值，无法反映用户实际的训练状态。通过在录制前采集用户输入的实际重量，分析记录将具备真实的上下文信息，让用户在回顾历史时可以将动作质量变化与重量进展结合来看。

## What Changes

- 拍摄引导页新增可选的重量输入字段，支持 kg / lb 两种单位切换，不填则跳过
- 分析请求新增可选的 `weight_kg` 字段，后端将其随分析结果一起持久化
- 历史记录列表卡片：有重量时显示实际值，无重量时隐藏该区域（不再显示硬编码占位值）
- 历史记录详情页：支持用户手动添加或编辑重量（仅修改本地记录）
- iOS 端新增单位偏好设置（kg / lb），作用于输入与展示

## Capabilities

### New Capabilities

- `training-weight-input`: 拍摄前重量输入能力，覆盖输入 UI、单位切换、值传递至分析请求的完整流程

### Modified Capabilities

- `api-contracts`: 分析请求新增可选字段 `weight_kg`（float64）；分析响应 / 历史查询结果新增可选字段 `weight_kg`
- `domain-models`: `HistoryRecord` 新增可选字段 `weight_kg`；本地存储新增 `unit_preference`（kg/lb）用户偏好
- `history-feature`: 历史记录列表与详情页的重量展示规则变更（有值显示、无值隐藏）；详情页新增编辑重量入口

## Impact

- **iOS**：`RecordingGuideView`（新增重量输入组件）、`AnalysisService`（上传时附带 weight_kg）、`HistoryView` / `HistoryDetailView`（展示与编辑）、`AppModels`（HistoryRecord 新增字段）、新增单位偏好存储（UserDefaults）
- **后端**：`AnalysisRequest`（新增可选 weight_kg 字段）、分析结果持久化层（`analysis_logs` 表新增 weight_kg 列）、`AnalysisResponse` 透传 weight_kg
- **API Contract**：`POST /v1/analysis` 请求体与响应体各新增一个可选字段
- **数据迁移**：`analysis_logs` 表新增可为 NULL 的 `weight_kg` 列（REAL 类型），存量记录该列为 NULL
