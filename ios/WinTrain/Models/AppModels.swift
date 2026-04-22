import Foundation

// MARK: - Weight Unit

enum WeightUnit: String, CaseIterable, Codable {
    case kg
    case lb

    var label: String { rawValue }
}

// MARK: - Weight Converter

enum WeightConverter {
    static func kgToLb(_ kg: Double) -> Double { kg * 2.20462 }
    static func lbToKg(_ lb: Double) -> Double { lb * 0.453592 }

    /// Format a kg value for display using the given unit preference.
    static func display(_ kg: Double, unit: WeightUnit) -> String {
        switch unit {
        case .kg:
            return "\(format(kg)) kg"
        case .lb:
            return "\(format(kgToLb(kg))) lb"
        }
    }

    private static func format(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        if rounded == rounded.rounded() {
            return String(Int(rounded))
        }
        return String(format: "%.1f", rounded)
    }
}

// MARK: - Weight Unit Preference

enum WeightUnitPreference {
    private static let key = "weightUnitPreference"

    static func read() -> WeightUnit {
        guard let raw = UserDefaults.standard.string(forKey: key),
              let unit = WeightUnit(rawValue: raw) else {
            return .kg
        }
        return unit
    }

    static func write(_ unit: WeightUnit) {
        UserDefaults.standard.set(unit.rawValue, forKey: key)
    }
}

enum ExerciseBodyPart: String, CaseIterable, Codable, Hashable, Identifiable {
    case legs
    case chest
    case back

    var id: String { rawValue }

    var title: String {
        switch self {
        case .legs:
            return "腿部"
        case .chest:
            return "胸部"
        case .back:
            return "背部"
        }
    }
}

struct Exercise: Identifiable, Hashable {
    let id: String
    let name: String
    let bodyPart: ExerciseBodyPart
    let targets: String
    let cameraHint: String
    let imageAssetName: String
    let defaultWeight: String
    let defaultReps: String

    var view: String {
        cameraHint
    }

    var guideCameraHeight: String {
        switch id {
        case "squat":
            return "髋部附近高度"
        case "bench-press":
            return "凳面到头部附近高度"
        case "barbell-row":
            return "腰部附近高度"
        case "deadlift":
            return "腰部到髋部附近高度"
        default:
            return "上半身到头部附近高度"
        }
    }

    var guideRequirements: [String] {
        switch id {
        case "squat":
            return [
                "能看到杠铃、躯干、髋、膝、踝、脚",
                "能观察杠铃路径与身体稳定性",
                "能看到完整下蹲和站起过程",
            ]
        case "bench-press":
            return [
                "能看到杠铃、手腕、前臂、肘、肩、胸廓",
                "能观察臀部和板凳的接触情况",
                "能看到完整下放和上推过程",
            ]
        case "barbell-row":
            return [
                "能看到头颈、躯干、髋、膝、小腿、肘部",
                "能观察躯干是否固定、是否起身借力",
                "能看到完整拉起和回程过程",
            ]
        case "deadlift":
            return [
                "能看到头颈、背部、髋、膝、小腿、杠铃",
                "能观察背部是否平直、杠铃是否贴近身体",
                "能看到完整起拉离地和锁定过程",
            ]
        default:
            return [
                "能看到头、肩、肘、杆、躯干",
                "能观察到身体是否后仰",
                "能看到下拉到底与放回过程",
            ]
        }
    }
}

struct FeedbackItem: Codable, Hashable, Identifiable {
    var id: Int { rank }
    let rank: Int
    let title: String
    let description: String
    let howToFix: String
    let cue: String
    let severity: String
    let clip: ClipRange?

    enum CodingKeys: String, CodingKey {
        case rank
        case title
        case description
        case howToFix = "how_to_fix"
        case cue
        case severity
        case clip
    }
}

struct ClipRange: Codable, Hashable {
    let startMS: Int
    let endMS: Int

    enum CodingKeys: String, CodingKey {
        case startMS = "start_ms"
        case endMS = "end_ms"
    }
}

struct QuotaSnapshot: Codable, Hashable {
    let plan: String
    let remainingTotalSuccesses: Int?
    let dailyRemainingSuccesses: Int?
    let isPro: Bool
    let snapshotAt: String
    let expiresAt: String

    enum CodingKeys: String, CodingKey {
        case plan
        case remainingTotalSuccesses = "remaining_total_successes"
        case dailyRemainingSuccesses = "daily_remaining_successes"
        case isPro = "is_pro"
        case snapshotAt = "snapshot_at"
        case expiresAt = "expires_at"
    }
}

struct AnalysisResult: Codable, Hashable {
    let sessionID: String
    let videoSource: String
    let status: String
    let exerciseID: String
    let overallSummary: String
    let memoryCue: String?
    let feedbacks: [FeedbackItem]
    let lowConfidenceReason: String?
    let weightKg: Double?
    let quota: QuotaSnapshot

    enum CodingKeys: String, CodingKey {
        case sessionID = "session_id"
        case videoSource = "video_source"
        case status
        case exerciseID = "exercise_id"
        case overallSummary = "overall_summary"
        case memoryCue = "memory_cue"
        case feedbacks
        case lowConfidenceReason = "low_confidence_reason"
        case weightKg = "weight_kg"
        case quota
    }
}

struct SubscriptionPayload: Codable, Hashable {
    let status: String
    let productID: String
    let expiresAt: String?

    enum CodingKeys: String, CodingKey {
        case status
        case productID = "product_id"
        case expiresAt = "expires_at"
    }
}

struct SubscriptionResult: Codable, Hashable {
    let subscription: SubscriptionPayload
    let quota: QuotaSnapshot
}

struct HistoryRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let sessionID: String
    let exerciseID: String
    let exerciseName: String
    let createdAt: Date
    let overallSummary: String
    let memoryCue: String?
    let primaryFeedbackTitle: String
    let localClipPath: String?
    var weightKg: Double?
    var weightUnit: WeightUnit
    let result: AnalysisResult

    init(id: UUID, sessionID: String, exerciseID: String, exerciseName: String,
         createdAt: Date, overallSummary: String, memoryCue: String?,
         primaryFeedbackTitle: String, localClipPath: String?,
         weightKg: Double?, weightUnit: WeightUnit = .kg, result: AnalysisResult) {
        self.id = id
        self.sessionID = sessionID
        self.exerciseID = exerciseID
        self.exerciseName = exerciseName
        self.createdAt = createdAt
        self.overallSummary = overallSummary
        self.memoryCue = memoryCue
        self.primaryFeedbackTitle = primaryFeedbackTitle
        self.localClipPath = localClipPath
        self.weightKg = weightKg
        self.weightUnit = weightUnit
        self.result = result
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        sessionID = try c.decode(String.self, forKey: .sessionID)
        exerciseID = try c.decode(String.self, forKey: .exerciseID)
        exerciseName = try c.decode(String.self, forKey: .exerciseName)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        overallSummary = try c.decode(String.self, forKey: .overallSummary)
        memoryCue = try c.decodeIfPresent(String.self, forKey: .memoryCue)
        primaryFeedbackTitle = try c.decode(String.self, forKey: .primaryFeedbackTitle)
        localClipPath = try c.decodeIfPresent(String.self, forKey: .localClipPath)
        weightKg = try c.decodeIfPresent(Double.self, forKey: .weightKg)
        weightUnit = (try? c.decode(WeightUnit.self, forKey: .weightUnit)) ?? .kg
        result = try c.decode(AnalysisResult.self, forKey: .result)
    }
}

enum AppError: Error, LocalizedError {
    case invalidResponse
    case invalidVideo
    case server(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "服务返回了无法识别的数据。"
        case .invalidVideo:
            return "请先选择一个有效的视频文件。"
        case .server(let message):
            return message
        }
    }
}

extension Exercise {
    static let supported: [Exercise] = [
        Exercise(
            id: "squat",
            name: "杠铃深蹲",
            bodyPart: .legs,
            targets: "股四头肌、臀大肌",
            cameraHint: "侧前方 30°～45°",
            imageAssetName: "SquatGuide",
            defaultWeight: "100kg",
            defaultReps: "12×4"
        ),
        Exercise(
            id: "lat-pulldown",
            name: "坐姿高位下拉",
            bodyPart: .back,
            targets: "背阔肌、大圆肌",
            cameraHint: "侧后方 30°～45°",
            imageAssetName: "LatPulldownGuide",
            defaultWeight: "50kg",
            defaultReps: "10×4"
        ),
        Exercise(
            id: "bench-press",
            name: "杠铃卧推",
            bodyPart: .chest,
            targets: "胸大肌、三角肌前束、肱三头肌",
            cameraHint: "侧前方 30°～45°",
            imageAssetName: "BenchPressGuide",
            defaultWeight: "60kg",
            defaultReps: "8×4"
        ),
        Exercise(
            id: "barbell-row",
            name: "杠铃划船",
            bodyPart: .back,
            targets: "背阔肌、大圆肌、菱形肌、后三角",
            cameraHint: "侧面 90°",
            imageAssetName: "BarbellRowGuide",
            defaultWeight: "60kg",
            defaultReps: "8×4"
        ),
        Exercise(
            id: "deadlift",
            name: "杠铃硬拉",
            bodyPart: .legs,
            targets: "臀大肌、腘绳肌、竖脊肌",
            cameraHint: "侧面 90°",
            imageAssetName: "DeadliftGuide",
            defaultWeight: "100kg",
            defaultReps: "5×4"
        ),
    ]

    static func find(_ id: String) -> Exercise {
        supported.first(where: { $0.id == id }) ?? supported[0]
    }

    static func supported(bodyPart: ExerciseBodyPart?) -> [Exercise] {
        guard let bodyPart else { return supported }
        return supported.filter { $0.bodyPart == bodyPart }
    }
}

