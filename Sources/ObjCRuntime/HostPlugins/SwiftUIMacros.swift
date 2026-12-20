// SPDX-License-Identifier: Apache-2.0
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct PreviewMacro: DeclarationMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let body = node.trailingClosure ?? node.arguments.last?.expression.as(ClosureExprSyntax.self) else {
            throw MacroExpansionErrorMessage("Preview requires a view-building closure")
        }
        let name = context.makeUniqueName("Preview")
        return [
            """
            private struct \(name): SwiftUI.PreviewProvider {
                @SwiftUI.ViewBuilder static var previews: some SwiftUI.View {
                    \(body.statements)
                }
            }
            """
        ]
    }
}

public struct EntryMacro: AccessorMacro, PeerMacro {
    private static func binding(
        of declaration: some DeclSyntaxProtocol
    ) throws -> (PatternBindingSyntax, TokenSyntax) {
        guard let variable = declaration.as(VariableDeclSyntax.self),
              variable.bindings.count == 1,
              let binding = variable.bindings.first,
              let identifier = binding.pattern.as(IdentifierPatternSyntax.self) else {
            throw MacroExpansionErrorMessage("Entry requires a single named property")
        }
        return (binding, identifier.identifier)
    }

    public static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        let (_, name) = try binding(of: declaration)
        let key = TokenSyntax.identifier("__Key_" + name.text)
        return [
            "get { self[\(key).self] }",
            "set { self[\(key).self] = newValue }"
        ]
    }

    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let (binding, name) = try binding(of: declaration)
        let key = TokenSyntax.identifier("__Key_" + name.text)
        let value = binding.initializer?.value ?? ExprSyntax("nil")
        if let type = binding.typeAnnotation?.type {
            return [
                """
                private enum \(key): SwiftUI.EnvironmentKey {
                    static var defaultValue: \(type) { \(value) }
                }
                """
            ]
        }
        guard binding.initializer != nil else {
            throw MacroExpansionErrorMessage("Entry requires a type or an initial value")
        }
        return [
            """
            private enum \(key): SwiftUI.EnvironmentKey {
                nonisolated(unsafe) static let defaultValue = \(value)
            }
            """
        ]
    }
}
