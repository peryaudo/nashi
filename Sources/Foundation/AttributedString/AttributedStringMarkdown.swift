// SPDX-License-Identifier: Apache-2.0
// The Markdown initializers of `AttributedString` and their options, which swift-foundation
// leaves out of its build (docs/spec/Foundation/AttributedString.md, "Markdown"):
// https://developer.apple.com/documentation/foundation/instantiating-attributed-strings-with-markdown-syntax
// https://developer.apple.com/documentation/foundation/attributedstring/markdownparsingoptions

import FoundationEssentials
internal import NashiRuntime

extension AttributedString {
    public struct MarkdownParsingOptions: Sendable {
        public enum FailurePolicy: Int, Hashable, Sendable {
            case throwError = 0
            case returnPartiallyParsedIfPossible = 1
        }

        public enum InterpretedSyntax: Int, Hashable, Sendable {
            case full = 0
            case inlineOnly = 1
            case inlineOnlyPreservingWhitespace = 2
        }

        public var allowsExtendedAttributes: Bool {
            get { nashiUnimplemented("AttributedString.MarkdownParsingOptions.allowsExtendedAttributes") }
            set { nashiUnimplemented("AttributedString.MarkdownParsingOptions.allowsExtendedAttributes") }
        }

        public var interpretedSyntax: InterpretedSyntax {
            get { nashiUnimplemented("AttributedString.MarkdownParsingOptions.interpretedSyntax") }
            set { nashiUnimplemented("AttributedString.MarkdownParsingOptions.interpretedSyntax") }
        }

        public var failurePolicy: FailurePolicy {
            get { nashiUnimplemented("AttributedString.MarkdownParsingOptions.failurePolicy") }
            set { nashiUnimplemented("AttributedString.MarkdownParsingOptions.failurePolicy") }
        }

        public var languageCode: String? {
            get { nashiUnimplemented("AttributedString.MarkdownParsingOptions.languageCode") }
            set { nashiUnimplemented("AttributedString.MarkdownParsingOptions.languageCode") }
        }

        public var appliesSourcePositionAttributes: Bool {
            get { nashiUnimplemented("AttributedString.MarkdownParsingOptions.appliesSourcePositionAttributes") }
            set { nashiUnimplemented("AttributedString.MarkdownParsingOptions.appliesSourcePositionAttributes") }
        }

        public init(
            allowsExtendedAttributes: Bool = false,
            interpretedSyntax: InterpretedSyntax = .full,
            failurePolicy: FailurePolicy = .throwError,
            languageCode: String? = nil
        ) {
            nashiUnimplemented("AttributedString.MarkdownParsingOptions.init(allowsExtendedAttributes:interpretedSyntax:failurePolicy:languageCode:)")
        }

        public init(
            allowsExtendedAttributes: Bool = false,
            interpretedSyntax: InterpretedSyntax = .full,
            failurePolicy: FailurePolicy = .throwError,
            languageCode: String? = nil,
            appliesSourcePositionAttributes: Bool = false
        ) {
            nashiUnimplemented("AttributedString.MarkdownParsingOptions.init(allowsExtendedAttributes:interpretedSyntax:failurePolicy:languageCode:appliesSourcePositionAttributes:)")
        }
    }

    public init(markdown: String, options: MarkdownParsingOptions = .init(), baseURL: URL? = nil) throws {
        nashiUnimplemented("AttributedString.init(markdown:options:baseURL:)")
    }

    public init<S: AttributeScope>(
        markdown: String,
        including scope: KeyPath<AttributeScopes, S.Type>,
        options: MarkdownParsingOptions = .init(),
        baseURL: URL? = nil
    ) throws {
        nashiUnimplemented("AttributedString.init(markdown:including:options:baseURL:)")
    }

    public init<S: AttributeScope>(
        markdown: String,
        including scope: S.Type,
        options: MarkdownParsingOptions = .init(),
        baseURL: URL? = nil
    ) throws {
        nashiUnimplemented("AttributedString.init(markdown:including:options:baseURL:)")
    }

    public init(markdown: Data, options: MarkdownParsingOptions = .init(), baseURL: URL? = nil) throws {
        nashiUnimplemented("AttributedString.init(markdown:options:baseURL:)")
    }

    public init<S: AttributeScope>(
        markdown: Data,
        including scope: KeyPath<AttributeScopes, S.Type>,
        options: MarkdownParsingOptions = .init(),
        baseURL: URL? = nil
    ) throws {
        nashiUnimplemented("AttributedString.init(markdown:including:options:baseURL:)")
    }

    public init<S: AttributeScope>(
        markdown: Data,
        including scope: S.Type,
        options: MarkdownParsingOptions = .init(),
        baseURL: URL? = nil
    ) throws {
        nashiUnimplemented("AttributedString.init(markdown:including:options:baseURL:)")
    }

    public init(contentsOf url: URL, options: MarkdownParsingOptions = .init(), baseURL: URL? = nil) throws {
        nashiUnimplemented("AttributedString.init(contentsOf:options:baseURL:)")
    }

    public init<S: AttributeScope>(
        contentsOf url: URL,
        including scope: KeyPath<AttributeScopes, S.Type>,
        options: MarkdownParsingOptions = .init(),
        baseURL: URL? = nil
    ) throws {
        nashiUnimplemented("AttributedString.init(contentsOf:including:options:baseURL:)")
    }

    public init<S: AttributeScope>(
        contentsOf url: URL,
        including scope: S.Type,
        options: MarkdownParsingOptions = .init(),
        baseURL: URL? = nil
    ) throws {
        nashiUnimplemented("AttributedString.init(contentsOf:including:options:baseURL:)")
    }
}
