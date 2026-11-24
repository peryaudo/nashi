// SPDX-License-Identifier: Apache-2.0
import SwiftParser
import SwiftSyntax

/// A name as written, with the names of the types whose bodies enclose the place it was written.
struct ScopedName: Hashable {
    var name: String
    var enclosing: [String]
}

/// What one Swift file refers to and declares, before the app's own declarations are taken out.
struct FileFacts {
    var imports: [String: Int] = [:]
    var typeReferences: [ScopedName: Int] = [:]
    /// Keys are `Type.member`, with the type as written, or `.member` when the receiver is a value.
    var memberReferences: [ScopedName: Int] = [:]
    var topLevelTypes: Set<String> = []
    /// Type names (and generic parameters) declared directly inside the type named by the key.
    var nestedTypes: [String: Set<String>] = [:]
    var declaredMembers: Set<String> = []
    var objcAttributes = 0
    var objcMembersAttributes = 0
    var selectors = 0
    var ifOSiOS = 0
    var ifCanImportUIKit = 0

    /// Nil when the source does not parse cleanly.
    static func collect(source: String) -> FileFacts? {
        let tree = Parser.parse(source: source)
        if tree.hasError {
            return nil
        }
        let collector = Collector(viewMode: .sourceAccurate)
        collector.walk(tree)
        return collector.facts
    }
}

private func identifier(_ token: TokenSyntax) -> String? {
    guard case .identifier(let text) = token.tokenKind else {
        return nil
    }
    return unquoted(text)
}

private func unquoted(_ text: String) -> String {
    text.count > 2 && text.hasPrefix("`") && text.hasSuffix("`") ? String(text.dropFirst().dropLast()) : text
}

private func isCapitalized(_ name: String) -> Bool {
    name.unicodeScalars.first.map { $0.properties.isUppercase } ?? false
}

private func root(_ name: String) -> String {
    String(name.prefix { $0 != "." })
}

/// `A.B` for a type written as a dotted path of identifiers; generic arguments are left out.
private func typePath(_ type: TypeSyntax) -> String? {
    if let simple = type.as(IdentifierTypeSyntax.self) {
        return identifier(simple.name)
    }
    if let member = type.as(MemberTypeSyntax.self), let base = typePath(member.baseType), let name = identifier(member.name) {
        return base + "." + name
    }
    return nil
}

/// `A.B` for an expression that, by its capitalized names, reads as a type.
private func typePath(_ expression: ExprSyntax) -> String? {
    if let generic = expression.as(GenericSpecializationExprSyntax.self) {
        return typePath(generic.expression)
    }
    if let reference = expression.as(DeclReferenceExprSyntax.self) {
        guard let name = identifier(reference.baseName), isCapitalized(name) else {
            return nil
        }
        return name
    }
    if let member = expression.as(MemberAccessExprSyntax.self), let base = member.base, let path = typePath(base),
        let name = identifier(member.declName.baseName), isCapitalized(name)
    {
        return path + "." + name
    }
    return nil
}

/// The call whose callee is `node`, looking through a generic argument list.
private func call(of node: some ExprSyntaxProtocol) -> FunctionCallExprSyntax? {
    var callee = Syntax(node)
    if let generic = callee.parent?.as(GenericSpecializationExprSyntax.self), generic.expression.id == callee.id {
        callee = Syntax(generic)
    }
    guard let call = callee.parent?.as(FunctionCallExprSyntax.self), call.calledExpression.id == callee.id else {
        return nil
    }
    return call
}

private func labels(_ call: FunctionCallExprSyntax) -> String {
    "(" + call.arguments.map { ($0.label.map { unquoted($0.text) } ?? "_") + ":" }.joined() + ")"
}

private func labels(_ names: DeclNameArgumentsSyntax) -> String {
    "(" + names.arguments.map { unquoted($0.name.text) + ":" }.joined() + ")"
}

private func labels(_ parameters: FunctionParameterClauseSyntax) -> String {
    "(" + parameters.parameters.map { unquoted($0.firstName.text) + ":" }.joined() + ")"
}

private func isOverride(_ modifiers: DeclModifierListSyntax) -> Bool {
    modifiers.contains { $0.name.tokenKind == .keyword(.override) }
}

/// Finds `os(iOS)` and `canImport(UIKit)` in the condition of one `#if` or `#elseif`.
private final class ConditionScan: SyntaxVisitor {
    var osIOS = false
    var canImportUIKit = false

    override func visit(_ node: FunctionCallExprSyntax) -> SyntaxVisitorContinueKind {
        if let callee = node.calledExpression.as(DeclReferenceExprSyntax.self),
            let argument = node.arguments.first, argument.label == nil,
            let name = argument.expression.as(DeclReferenceExprSyntax.self)
        {
            if callee.baseName.text == "os" && name.baseName.text == "iOS" && node.arguments.count == 1 {
                osIOS = true
            }
            if callee.baseName.text == "canImport" && name.baseName.text == "UIKit" {
                canImportUIKit = true
            }
        }
        return .visitChildren
    }
}

private final class Collector: SyntaxVisitor {
    var facts = FileFacts()
    private var enclosingTypes: [[String]] = []
    private var context: [String] = []
    private var genericScopes: [Set<String>] = []

    // MARK: scopes

    private func pushTypes(_ names: [String]) {
        enclosingTypes.append(names)
        context = Set(enclosingTypes.joined()).sorted()
    }

    private func popTypes() {
        enclosingTypes.removeLast()
        context = Set(enclosingTypes.joined()).sorted()
    }

    private func genericNames(_ clause: GenericParameterClauseSyntax?) -> Set<String> {
        Set((clause?.parameters ?? []).compactMap { identifier($0.name) })
    }

    private func declareType(_ token: TokenSyntax) -> String? {
        guard let name = identifier(token) else {
            return nil
        }
        if let parent = enclosingTypes.last(where: { !$0.isEmpty })?.last {
            facts.nestedTypes[parent, default: []].insert(name)
        } else {
            facts.topLevelTypes.insert(name)
        }
        return name
    }

    private func enterType(_ token: TokenSyntax, _ generics: GenericParameterClauseSyntax?) -> SyntaxVisitorContinueKind {
        let name = declareType(token)
        if let name {
            facts.nestedTypes[name, default: []].formUnion(genericNames(generics))
        }
        pushTypes(name.map { [$0] } ?? [])
        return .visitChildren
    }

    private func isMember(_ node: some DeclSyntaxProtocol) -> Bool {
        node.parent?.is(MemberBlockItemSyntax.self) ?? false
    }

    // MARK: references

    private func record(type name: String) {
        if !genericScopes.contains(where: { $0.contains(root(name)) }) {
            facts.typeReferences[ScopedName(name: name, enclosing: context), default: 0] += 1
        }
    }

    private func record(member name: String) {
        if name.hasPrefix(".") || !genericScopes.contains(where: { $0.contains(root(name)) }) {
            facts.memberReferences[ScopedName(name: name, enclosing: context), default: 0] += 1
        }
    }

    // MARK: declarations

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind { enterType(node.name, node.genericParameterClause) }
    override func visitPost(_ node: ClassDeclSyntax) { popTypes() }
    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind { enterType(node.name, node.genericParameterClause) }
    override func visitPost(_ node: StructDeclSyntax) { popTypes() }
    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind { enterType(node.name, node.genericParameterClause) }
    override func visitPost(_ node: EnumDeclSyntax) { popTypes() }
    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind { enterType(node.name, node.genericParameterClause) }
    override func visitPost(_ node: ActorDeclSyntax) { popTypes() }
    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind { enterType(node.name, nil) }
    override func visitPost(_ node: ProtocolDeclSyntax) { popTypes() }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        pushTypes(typePath(node.extendedType)?.split(separator: ".").map(String.init) ?? [])
        return .visitChildren
    }
    override func visitPost(_ node: ExtensionDeclSyntax) { popTypes() }

    override func visit(_ node: AssociatedTypeDeclSyntax) -> SyntaxVisitorContinueKind {
        _ = declareType(node.name)
        return .visitChildren
    }

    override func visit(_ node: TypeAliasDeclSyntax) -> SyntaxVisitorContinueKind {
        _ = declareType(node.name)
        genericScopes.append(genericNames(node.genericParameterClause))
        return .visitChildren
    }
    override func visitPost(_ node: TypeAliasDeclSyntax) { genericScopes.removeLast() }

    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        if isMember(node), !isOverride(node.modifiers), let name = identifier(node.name) {
            facts.declaredMembers.insert("." + name + labels(node.signature.parameterClause))
        }
        genericScopes.append(genericNames(node.genericParameterClause))
        return .visitChildren
    }
    override func visitPost(_ node: FunctionDeclSyntax) { genericScopes.removeLast() }

    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        if isMember(node), !isOverride(node.modifiers) {
            facts.declaredMembers.insert(".init" + labels(node.signature.parameterClause))
        }
        genericScopes.append(genericNames(node.genericParameterClause))
        return .visitChildren
    }
    override func visitPost(_ node: InitializerDeclSyntax) { genericScopes.removeLast() }

    override func visit(_ node: SubscriptDeclSyntax) -> SyntaxVisitorContinueKind {
        genericScopes.append(genericNames(node.genericParameterClause))
        return .visitChildren
    }
    override func visitPost(_ node: SubscriptDeclSyntax) { genericScopes.removeLast() }

    override func visit(_ node: VariableDeclSyntax) -> SyntaxVisitorContinueKind {
        if isMember(node), !isOverride(node.modifiers) {
            for binding in node.bindings {
                if let name = binding.pattern.as(IdentifierPatternSyntax.self).flatMap({ identifier($0.identifier) }) {
                    facts.declaredMembers.insert("." + name)
                }
            }
        }
        return .visitChildren
    }

    override func visit(_ node: EnumCaseElementSyntax) -> SyntaxVisitorContinueKind {
        if let name = identifier(node.name) {
            let payload = node.parameterClause.map { clause in
                "(" + clause.parameters.map { ($0.firstName.map { unquoted($0.text) } ?? "_") + ":" }.joined() + ")"
            }
            facts.declaredMembers.insert("." + name + (payload ?? ""))
        }
        return .visitChildren
    }

    // MARK: what is tallied

    override func visit(_ node: ImportDeclSyntax) -> SyntaxVisitorContinueKind {
        if let module = node.path.first.map({ unquoted($0.name.text) }) {
            facts.imports[module, default: 0] += 1
        }
        return .skipChildren
    }

    override func visit(_ node: AttributeSyntax) -> SyntaxVisitorContinueKind {
        if let name = typePath(node.attributeName) {
            if name == "objc" {
                facts.objcAttributes += 1
            } else if name == "objcMembers" {
                facts.objcMembersAttributes += 1
            } else if isCapitalized(name) {
                record(type: name)
            }
        }
        if let arguments = node.arguments {
            walk(arguments)
        }
        return .skipChildren
    }

    override func visit(_ node: MacroExpansionExprSyntax) -> SyntaxVisitorContinueKind {
        if node.macroName.text == "selector" {
            facts.selectors += 1
        }
        return .visitChildren
    }

    override func visit(_ node: IfConfigClauseSyntax) -> SyntaxVisitorContinueKind {
        if let condition = node.condition {
            let scan = ConditionScan(viewMode: .sourceAccurate)
            scan.walk(condition)
            facts.ifOSiOS += scan.osIOS ? 1 : 0
            facts.ifCanImportUIKit += scan.canImportUIKit ? 1 : 0
        }
        if let elements = node.elements {
            walk(elements)
        }
        return .skipChildren
    }

    override func visit(_ node: IdentifierTypeSyntax) -> SyntaxVisitorContinueKind {
        if let name = identifier(node.name) {
            record(type: name)
        }
        return .visitChildren
    }

    override func visit(_ node: MemberTypeSyntax) -> SyntaxVisitorContinueKind {
        if let path = typePath(TypeSyntax(node)) {
            record(type: path)
        }
        return .visitChildren
    }

    override func visit(_ node: DeclReferenceExprSyntax) -> SyntaxVisitorContinueKind {
        if let name = identifier(node.baseName), isCapitalized(name) {
            record(type: name)
            if let call = call(of: node) {
                record(member: name + ".init" + labels(call))
            }
        }
        return .visitChildren
    }

    override func visit(_ node: MemberAccessExprSyntax) -> SyntaxVisitorContinueKind {
        let called = call(of: node)
        if let path = typePath(ExprSyntax(node)) {
            record(type: path)
            if let called {
                record(member: path + ".init" + labels(called))
            }
        } else {
            let token = node.declName.baseName
            let name = token.tokenKind == .keyword(.`init`) ? "init" : identifier(token)
            if let name {
                let arguments = node.declName.argumentNames.map { labels($0) } ?? called.map { labels($0) } ?? ""
                record(member: (node.base.flatMap { typePath($0) } ?? "") + "." + name + arguments)
            }
        }
        if let base = node.base {
            walk(base)
        }
        return .skipChildren
    }

    override func visit(_ node: KeyPathPropertyComponentSyntax) -> SyntaxVisitorContinueKind {
        if let name = identifier(node.declName.baseName) {
            record(member: "." + name)
        }
        return .skipChildren
    }
}
