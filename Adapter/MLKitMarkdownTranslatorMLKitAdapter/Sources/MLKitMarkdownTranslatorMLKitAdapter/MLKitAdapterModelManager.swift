import Foundation
import MLKitMarkdownTranslator

public final class MLKitAdapterModelManager: ModelManager {
    private let normalizer: LanguageTagNormalizer
    private let registry = ModelRegistry()

    public init() {
        self.normalizer = LanguageTagNormalizer()
    }

    init(normalizer: LanguageTagNormalizer) {
        self.normalizer = normalizer
    }

    public func isModelDownloaded(options: MarkdownTranslationOptions) -> Bool {
        guard let pair = try? normalizer.normalizedPair(options: options) else {
            return false
        }

        return registry.contains(pair)
    }

    public func downloadModel(options: MarkdownTranslationOptions) async throws {
        let pair = try normalizer.normalizedPair(options: options)
        registry.insert(pair)
    }

    public func deleteModel(options: MarkdownTranslationOptions) async throws {
        let pair = try normalizer.normalizedPair(options: options)
        registry.remove(pair)
    }

    internal func downloadedPairCount() -> Int {
        registry.count()
    }
}

private final class ModelRegistry {
    private let lock = NSLock()
    private var pairs: Set<NormalizedLanguagePair> = []

    func contains(_ pair: NormalizedLanguagePair) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return pairs.contains(pair)
    }

    func insert(_ pair: NormalizedLanguagePair) {
        lock.lock(); defer { lock.unlock() }
        pairs.insert(pair)
    }

    func remove(_ pair: NormalizedLanguagePair) {
        lock.lock(); defer { lock.unlock() }
        pairs.remove(pair)
    }

    func count() -> Int {
        lock.lock(); defer { lock.unlock() }
        return pairs.count
    }
}
