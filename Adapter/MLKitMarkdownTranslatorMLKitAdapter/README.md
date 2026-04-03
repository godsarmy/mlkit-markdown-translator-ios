# MLKit Adapter

This directory is reserved for the ML Kit adapter target that wraps the `MLKitMarkdownTranslator` core package.

Keep all ML Kit imports and lifecycle touches (model download/delete, error mapping, adapter serialization) inside this folder so the core package remains ML Kit-free.
