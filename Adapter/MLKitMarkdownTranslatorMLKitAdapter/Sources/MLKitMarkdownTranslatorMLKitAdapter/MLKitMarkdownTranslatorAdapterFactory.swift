import MLKitMarkdownTranslator

public enum MLKitMarkdownTranslatorAdapterFactory {
    public static func makeTranslator() -> MLKitMarkdownTranslator {
        let modelManager = MLKitAdapterModelManager()
        let engine = MLKitTranslationEngine(modelManager: modelManager)
        return MLKitMarkdownTranslator(engine: engine, modelManager: modelManager)
    }
}
