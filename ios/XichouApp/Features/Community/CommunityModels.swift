import Foundation

enum CommunityFeedCategory: String, CaseIterable, Identifiable {
    case activity = "动态"
    case plans = "计划"
    case experience = "经验"
    case questions = "问答"

    var id: String { rawValue }
}
