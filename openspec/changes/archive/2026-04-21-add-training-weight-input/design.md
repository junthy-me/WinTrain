## Context

当前历史记录中显示的重量是硬编码在 `Exercise` 模型里的示意值（如深蹲 100kg），不与用户的实际训练参数挂钩。本变更在录制前采集用户自填的训练重量，经由分析请求传入后端持久化，最终在历史记录中展示真实值。

涉及层次：iOS UI（拍摄引导、历史列表、历史详情）、API 请求/响应结构、后端分析记录持久化（SQLite）。

## Goals / Non-Goals

**Goals:**
- 拍摄引导页新增可选重量输入，支持 kg/lb 切换
- weight_kg 随分析请求传入后端，持久化至 analysis_logs 表
- 历史记录列表和详情正确展示重量（有值显示、无值隐藏）
- 历史详情页支持本地编辑重量（不触发重新分析）
- 单位偏好存于 UserDefaults，全局生效

**Non-Goals:**
- 次数（reps）字段——本变更不涉及
- 重量影响 LLM 分析逻辑——weight_kg 仅作为记录字段存储，不传入 prompt
- 服务端历史记录编辑 API——重量编辑为纯本地操作
- 后端历史查询接口变更——本变更仅修改分析接口，历史查询接口不在本次范围

## Decisions

### 1. 始终以 kg 为内部存储和传输单位

**决策**：iOS 端和后端均以 kg 为规范单位。用户在 UI 上选 lb 时，iOS 负责换算（输入时 lb→kg 入库，展示时 kg→lb）；后端只处理 kg。

**理由**：避免前后端各自维护单位逻辑；kg 是国际单位，便于未来数据分析；换算逻辑集中在 iOS 一处，可测性强。

**替代方案**：存储用户输入的原始值加单位字段——增加了 schema 复杂度，后端需感知单位，被排除。

---

### 2. weight_kg 为可选字段，不填不影响分析

**决策**：`AnalysisRequest.weight_kg` 为 `*float64`（Go）/`Double?`（Swift），缺省时整条链路静默忽略。

**理由**：用户不填不应产生任何阻断；现有测试和历史记录均无此字段，向后兼容。

---

### 3. 历史记录本地编辑仅修改本地 SQLite，不发起网络请求

**决策**：重量编辑是对 `HistoryRecord` 的本地更新操作，不走后端接口。

**理由**：MVP v1 无账户系统，本地即为数据唯一来源；避免引入额外的后端 PATCH 接口；重量只是辅助信息，本地修改风险可接受。

---

### 4. 单位偏好存于 UserDefaults（key: `weightUnitPreference`，值: `"kg"` / `"lb"`）

**决策**：使用 UserDefaults 持久化单位偏好，默认 kg。

**理由**：轻量、无需引入额外依赖；单位偏好是设备级配置，UserDefaults 语义匹配。

---

### 5. 后端数据迁移：analysis_logs 表新增 weight_kg 列（REAL, NULL）

**决策**：直接 ALTER TABLE 为存量记录补充 NULL 值的 weight_kg 列，不做数据回填。

**理由**：存量记录确实没有重量数据，NULL 是语义正确的表示；ALTER TABLE ADD COLUMN 是 SQLite 的安全操作。

## Risks / Trade-offs

- **lb/kg 换算精度**：float64 换算（1 lb = 0.453592 kg）在极端值下有舍入误差 → 展示时四舍五入到 0.1 即可规避感知
- **用户输入无效值**：用户可能输入非常规重量（如 0、9999）→ iOS 端设置合理输入范围（0.5–500 kg），超出范围时不提交该字段
- **历史记录本地编辑与分析结果的一致性**：重量编辑后本地记录与后端 analysis_logs 中存储的值会不一致 → 这是有意设计（本地编辑为用户修正错误输入的途径），可接受

## Migration Plan

1. 后端：`analysis_logs` 表执行 `ALTER TABLE analysis_logs ADD COLUMN weight_kg REAL`（服务启动时自动执行，幂等）
2. iOS：`HistoryRecord` 模型新增 `var weightKg: Double?`，本地 SQLite 同步 `ALTER TABLE` 迁移（app 启动时版本检测）
3. 历史列表：移除对 `Exercise.defaultWeight` / `Exercise.defaultReps` 的读取，改为读 `HistoryRecord.weightKg`

## Open Questions

- 无
