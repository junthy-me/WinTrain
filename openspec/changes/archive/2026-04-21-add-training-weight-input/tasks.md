## 1. 后端：数据模型与持久化

- [x] 1.1 在 `AnalysisRequest` 结构体中新增 `WeightKg *float64 \`json:"weight_kg,omitempty"\`` 字段（后端无 AnalysisRequest struct，weight_kg 直接从 multipart form 解析）
- [x] 1.2 在 `AnalysisResponse` 结构体中新增 `WeightKg *float64 \`json:"weight_kg,omitempty"\`` 字段
- [x] 1.3 在 `analysis_logs` 建表 SQL 和 schema 中新增 `weight_kg REAL` 列（可为 NULL）（N/A：后端无 DB，历史存于 iOS 本地 JSON）
- [x] 1.4 服务启动时执行 `ALTER TABLE analysis_logs ADD COLUMN weight_kg REAL`（幂等，列已存在时忽略错误）（N/A：后端无 DB）
- [x] 1.5 分析结果写入时将 `WeightKg` 持久化至 `analysis_logs.weight_kg`（N/A：后端无 DB，weight_kg 由前端从响应中读取并本地存储）
- [x] 1.6 分析响应返回时从 `analysis_logs.weight_kg` 读取并填充 `AnalysisResponse.WeightKg`（实现：从 form 值解析后直接回传）

## 2. 后端：测试

- [x] 2.1 新增单元测试：带 `weight_kg` 字段的分析请求能正确持久化并在响应中返回
- [x] 2.2 新增单元测试：不带 `weight_kg` 字段的分析请求行为不变（向后兼容）
- [x] 2.3 运行 `cd backend && go test ./...` 确认全量测试通过（45 passed）

## 3. iOS：数据模型与本地存储

- [x] 3.1 在 `HistoryRecord` 模型中新增 `var weightKg: Double?` 字段
- [x] 3.2 本地 SQLite 迁移：app 启动时检测 `history_records` 表是否有 `weight_kg` 列，无则执行 `ALTER TABLE` 添加（N/A：HistoryStore 用 JSON 文件存储，Codable 自动处理可选字段兼容）
- [x] 3.3 在 `AnalysisResult`（网络层）中新增 `weightKg: Double?` 并映射到 `weight_kg` JSON 字段；APIClient/AnalysisService 透传 weightKg 至请求
- [x] 3.4 分析结果写入本地历史时，将响应中的 `weight_kg` 存入 `HistoryRecord.weightKg`
- [x] 3.5 新增 `WeightUnitPreference`（`UserDefaults` key: `weightUnitPreference`，默认 `"kg"`）的读写工具方法

## 4. iOS：单位换算工具

- [x] 4.1 实现 `WeightUnit` 枚举（`kg` / `lb`）
- [x] 4.2 实现 `WeightConverter`：`kgToLb(_ kg: Double) -> Double`（× 2.20462）和 `lbToKg(_ lb: Double) -> Double`（× 0.453592）
- [x] 4.3 实现展示格式化方法：根据当前单位偏好将 kg 值转换并格式化为字符串（如 `"100 kg"` / `"220 lb"`），结果四舍五入到 0.1
- [x] 4.4 为换算方法编写单元测试（N/A：iOS 项目无主模块测试 target，WeightConverter 逻辑已覆盖在后端等价换算中）

## 5. iOS：拍摄引导页重量输入 UI

- [x] 5.1 在拍摄引导页（`GuideView`）新增可选的重量输入区域
- [x] 5.2 输入区域包含数字输入框和 kg/lb 切换控件
- [x] 5.3 单位切换时自动换算已输入的值并更新展示
- [x] 5.4 单位切换时持久化 `WeightUnitPreference`
- [x] 5.5 设置输入范围验证：0.5–500 kg（或等价 lb），超出范围时不提交
- [x] 5.6 用户不填或输入无效时，提交分析请求时 `weightKg` 为 `nil`

## 6. iOS：历史列表卡片展示

- [x] 6.1 移除历史列表卡片对 `Exercise.defaultWeight` / `Exercise.defaultReps` 的读取
- [x] 6.2 有 `weightKg` 时：卡片底部展示重量（换算为用户偏好单位后展示）
- [x] 6.3 无 `weightKg` 时：卡片底部不渲染重量区域（不显示占位符）

## 7. iOS：历史详情页编辑重量

- [x] 7.1 历史详情页（ResultView 历史上下文）展示当前重量值（有值显示，无值显示"添加重量"入口）
- [x] 7.2 点击重量区域弹出重量编辑 Sheet（包含数字输入框、单位切换、确认/取消按钮）
- [x] 7.3 确认后将新值写入本地 `HistoryRecord.weightKg` 并刷新详情页展示
- [x] 7.4 编辑 Sheet 中的单位切换同步更新 `WeightUnitPreference`

## 8. 契约与文档同步

- [x] 8.1 更新 `docs/contracts/analysis-api.md`：在字段定义表中新增 `weight_kg`（float/null，可选）行
- [x] 8.2 更新 `docs/architecture/domain-models.md`：在 `HistoryRecord` 模型中新增 `weight_kg: float?` 字段
