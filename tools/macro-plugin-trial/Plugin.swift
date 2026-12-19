// SPDX-License-Identifier: Apache-2.0
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
@_spi(PluginMessage) import SwiftCompilerPluginMessageHandling

struct Member: MemberMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        ["var doubled: Int { value * 2 }"]
    }
}

struct Peer: PeerMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        ["func peerValue() -> Int { 7 }"]
    }
}

struct Expression: ExpressionMacro {
    static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        guard let argument = node.arguments.first?.expression else {
            throw TrialError.missingArgument
        }
        return "(\(argument)) + 1"
    }
}

enum TrialError: Error {
    case missingArgument
    case unknownMacro(String, String)
}

// Use the pinned SwiftSyntax host's message transport (PluginMessage SPI).
struct TrialProvider: PluginProvider {
    func resolveMacro(moduleName: String, typeName: String) throws -> Macro.Type {
        if moduleName == "TrialPlugin" {
            switch typeName {
            case "Member": return Member.self
            case "Peer": return Peer.self
            case "Expression": return Expression.self
            default: break
            }
        }
        throw TrialError.unknownMacro(moduleName, typeName)
    }
}

@main
struct TrialPlugin {
    static func main() throws {
        let connection = try StandardIOMessageConnection()
        try CompilerPluginMessageListener(connection: connection, provider: TrialProvider()).main()
    }
}
