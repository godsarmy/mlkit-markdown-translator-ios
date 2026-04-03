import Foundation

public protocol ModelManager {
    func isModelDownloaded(options: MarkdownTranslationOptions) -> Bool
    func downloadModel(options: MarkdownTranslationOptions) async throws
    func deleteModel(options: MarkdownTranslationOptions) async throws
}
