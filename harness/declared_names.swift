// SPDX-License-Identifier: Apache-2.0
// See harness/private-text.md, declaration reader protocol version 1.
// For harness/private_text.py: reads NUL-terminated paths of Swift files from standard input and
// prints each name they declare on a line of its own, with a type marker, in every branch of #if. Exits 1, naming
// nothing, when a file cannot be read as UTF-8 or the parser reports an error in it.
import Foundation
import SwiftParser
import SwiftSyntax

final class Names: SyntaxVisitor {
    var names: Set<String> = []
    var types: Set<String> = []

    private func add(_ token: TokenSyntax?, type: Bool = false) {
        guard let token else { return }
        let name = token.identifier?.name ?? token.text
        names.insert(name)
        if type { types.insert(name) }
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name, type: true); return .visitChildren }
    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name, type: true); return .visitChildren }
    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name, type: true); return .visitChildren }
    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name, type: true); return .visitChildren }
    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name, type: true); return .visitChildren }
    override func visit(_ node: TypeAliasDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name, type: true); return .visitChildren }
    override func visit(_ node: AssociatedTypeDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name, type: true); return .visitChildren }
    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }
    override func visit(_ node: MacroDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }
    override func visit(_ node: OperatorDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }
    override func visit(_ node: PrecedenceGroupDeclSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }
    override func visit(_ node: EnumCaseElementSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }
    override func visit(_ node: GenericParameterSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }
    override func visit(_ node: IdentifierPatternSyntax) -> SyntaxVisitorContinueKind { add(node.identifier); return .visitChildren }
    override func visit(_ node: ClosureCaptureSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }
    override func visit(_ node: ClosureShorthandParameterSyntax) -> SyntaxVisitorContinueKind { add(node.name); return .visitChildren }

    override func visit(_ node: FunctionParameterSyntax) -> SyntaxVisitorContinueKind {
        add(node.firstName)
        add(node.secondName)
        return .visitChildren
    }

    override func visit(_ node: ClosureParameterSyntax) -> SyntaxVisitorContinueKind {
        add(node.firstName)
        add(node.secondName)
        return .visitChildren
    }

    override func visit(_ node: EnumCaseParameterSyntax) -> SyntaxVisitorContinueKind {
        add(node.firstName)
        add(node.secondName)
        return .visitChildren
    }

    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        names.insert("init")
        return .visitChildren
    }

    override func visit(_ node: SubscriptDeclSyntax) -> SyntaxVisitorContinueKind {
        names.insert("subscript")
        return .visitChildren
    }

    // `case let .some(name)` binds names that the tree holds as references.
    override func visit(_ node: ValueBindingPatternSyntax) -> SyntaxVisitorContinueKind {
        for token in node.tokens(viewMode: .sourceAccurate) {
            if case .identifier = token.tokenKind { add(token) }
        }
        return .visitChildren
    }
}

func fail() -> Never {
    exit(1)
}

let visitor = Names(viewMode: .sourceAccurate)
for path in FileHandle.standardInput.readDataToEndOfFile().split(separator: 0) {
    guard let data = FileManager.default.contents(atPath: String(decoding: path, as: UTF8.self)),
          let source = String(data: data, encoding: .utf8) else { fail() }
    let tree = Parser.parse(source: source)
    if tree.hasError { fail() }
    visitor.walk(tree)
}
for name in visitor.names {
    print((visitor.types.contains(name) ? "type" : "other") + "\t" + name)
}
