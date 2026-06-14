import Foundation
import SwiftUI

@MainActor
final class CommunityViewModel: ObservableObject {
    @Published var selectedCategory: CommunityFeedCategory = .activity
    @Published var searchText: String = ""
    @Published var selectedTemplate: TemplatePreviewModel?
    @Published var isShowingForkSheet = false
    @Published var forkSourceTemplate: TemplatePreviewModel?
    @Published var isShowingComposer = false

    func filteredTemplates(from templates: [TemplatePreviewModel]) -> [TemplatePreviewModel] {
        guard !normalizedSearchText.isEmpty else { return templates }
        return templates.filter { template in
            [template.title, template.subtitle, template.city, template.authorName, template.budgetRange]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(normalizedSearchText)
            || template.styleTags.joined(separator: " ").localizedCaseInsensitiveContains(normalizedSearchText)
        }
    }

    func filteredPosts(from posts: [CommunityPostModel]) -> [CommunityPostModel] {
        guard !normalizedSearchText.isEmpty else { return posts }
        return posts.filter { post in
            [post.title, post.excerpt, post.authorName, post.type.displayName]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(normalizedSearchText)
            || post.tags.joined(separator: " ").localizedCaseInsensitiveContains(normalizedSearchText)
        }
    }

    func featuredTemplate(from templates: [TemplatePreviewModel]) -> TemplatePreviewModel? {
        filteredTemplates(from: templates).first ?? templates.first
    }

    func featuredPost(from posts: [CommunityPostModel]) -> CommunityPostModel? {
        filteredPosts(from: posts).first ?? posts.first
    }

    func openTemplate(_ template: TemplatePreviewModel) {
        selectedTemplate = template
    }

    func promptFork(for template: TemplatePreviewModel) {
        forkSourceTemplate = template
        isShowingForkSheet = true
    }

    func completeFork() {
        isShowingForkSheet = false
        forkSourceTemplate = nil
    }

    func templateTitle(for id: UUID?, in templates: [TemplatePreviewModel]) -> String? {
        guard let id else { return nil }
        return templates.first(where: { $0.id == id })?.title
    }

    private var normalizedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
