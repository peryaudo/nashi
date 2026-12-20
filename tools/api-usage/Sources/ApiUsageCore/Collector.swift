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
    /// Types declared at the top level of the file, not those local to a body of code.
    var topLevelTypes: Set<String> = []
    /// Type names (and generic parameters) declared directly inside the type named by the key.
    var nestedTypes: [String: Set<String>] = [:]
    var declaredMembers: Set<String> = []
    var inheritedTypes: [String: Set<String>] = [:]
    var typeAttributes: [String: Set<String>] = [:]
    var propertyTypes: [String: Set<String>] = [:]
    var objcAttributes = 0
    var objcMembersAttributes = 0
    var selectors = 0
    var ifOSiOS = 0
    var ifCanImportUIKit = 0

    /// Nil when the source does not parse cleanly.
    static func collect(source: String, extendedReferences: Bool = false) -> FileFacts? {
        let tree = Parser.parse(source: source)
        if tree.hasError {
            return nil
        }
        let collector = Collector(viewMode: .sourceAccurate)
        collector.extendedReferences = extendedReferences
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
    String(name.prefix { $0 != "." && $0 != "<" })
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

private func declaredTypeName(_ declaration: DeclSyntax) -> TokenSyntax? {
    if let node = declaration.as(ClassDeclSyntax.self) { return node.name }
    if let node = declaration.as(StructDeclSyntax.self) { return node.name }
    if let node = declaration.as(EnumDeclSyntax.self) { return node.name }
    if let node = declaration.as(ActorDeclSyntax.self) { return node.name }
    if let node = declaration.as(ProtocolDeclSyntax.self) { return node.name }
    if let node = declaration.as(TypeAliasDeclSyntax.self) { return node.name }
    if let node = declaration.as(AssociatedTypeDeclSyntax.self) { return node.name }
    return nil
}

/// Adds the names of the types `declaration` declares in the scope it stands in: its own, or
/// those of every branch when it is an `#if`.
private func addTypeNames(of declaration: DeclSyntax, to names: inout Set<String>) {
    if let name = declaredTypeName(declaration).flatMap({ identifier($0) }) {
        names.insert(name)
    }
    guard let configuration = declaration.as(IfConfigDeclSyntax.self) else {
        return
    }
    for clause in configuration.clauses {
        switch clause.elements {
        case .statements(let statements): names.formUnion(typeNames(declaredIn: statements))
        case .decls(let members): names.formUnion(typeNames(declaredIn: members))
        default: break
        }
    }
}

private func typeNames(declaredIn statements: CodeBlockItemListSyntax) -> Set<String> {
    var names: Set<String> = []
    for statement in statements {
        if case .decl(let declaration) = statement.item {
            addTypeNames(of: declaration, to: &names)
        }
    }
    return names
}

private func typeNames(declaredIn members: MemberBlockItemListSyntax) -> Set<String> {
    var names: Set<String> = []
    for member in members {
        addTypeNames(of: member.decl, to: &names)
    }
    return names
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
    var extendedReferences = false
    private var enclosingTypes: [[String]] = []
    private var context: [String] = []
    /// Names that stand for no framework type where they are in scope: generic parameters, and
    /// the types declared in a body of code or in an extension of a type without a name.
    private var genericScopes: [Set<String>] = []
    /// How many bodies of code and extensions of unnamed types enclose the node being visited.
    /// A type declared inside one is known only there, never to the rest of the app.
    private var localDepth = 0
    private var memberBlockIsLocal: [Bool] = []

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
        if localDepth > 0 {
            return name
        }
        if let parent = enclosingTypes.last(where: { !$0.isEmpty })?.last {
            facts.nestedTypes[parent, default: []].insert(name)
            if extendedReferences {
                let owner = enclosingTypes.flatMap { $0 }.joined(separator: ".")
                facts.declaredMembers.insert(owner + "." + name)
            }
        } else {
            facts.topLevelTypes.insert(name)
        }
        return name
    }

    private func enterType(_ token: TokenSyntax, _ generics: GenericParameterClauseSyntax?) -> SyntaxVisitorContinueKind {
        let name = declareType(token)
        if localDepth > 0 {
            genericScopes.append(genericNames(generics))
            pushTypes([])
        } else {
            if let name {
                facts.nestedTypes[name, default: []].formUnion(genericNames(generics))
            }
            genericScopes.append([])
            pushTypes(name.map { [$0] } ?? [])
        }
        return .visitChildren
    }

    private func leaveType() {
        popTypes()
        genericScopes.removeLast()
    }

    /// Whether `node` is a scope of its own; the statements of the file and of an `#if` branch
    /// belong to the scope around them.
    private func isLocalScope(_ node: CodeBlockItemListSyntax) -> Bool {
        guard let parent = node.parent else {
            return false
        }
        return !parent.is(SourceFileSyntax.self) && !parent.is(IfConfigClauseSyntax.self)
    }

    override func visit(_ node: CodeBlockItemListSyntax) -> SyntaxVisitorContinueKind {
        if isLocalScope(node) {
            genericScopes.append(typeNames(declaredIn: node))
            localDepth += 1
        }
        return .visitChildren
    }

    override func visitPost(_ node: CodeBlockItemListSyntax) {
        if isLocalScope(node) {
            genericScopes.removeLast()
            localDepth -= 1
        }
    }

    override func visit(_ node: MemberBlockSyntax) -> SyntaxVisitorContinueKind {
        let unnamed = node.parent?.as(ExtensionDeclSyntax.self).map { typePath($0.extendedType) == nil } ?? false
        let local = localDepth > 0 || unnamed
        memberBlockIsLocal.append(local)
        if local {
            genericScopes.append(typeNames(declaredIn: node.members))
            localDepth += 1
        }
        return .visitChildren
    }

    override func visitPost(_ node: MemberBlockSyntax) {
        if memberBlockIsLocal.removeLast() {
            genericScopes.removeLast()
            localDepth -= 1
        }
    }

    private func isMember(_ node: some DeclSyntaxProtocol) -> Bool {
        node.parent?.is(MemberBlockItemSyntax.self) ?? false
    }

    /// In the report mode, retain the owner as well as the existing receiver-less spelling.
    private func recordDeclaredMember(_ spelling: String) {
        let owner = enclosingTypes.flatMap { $0 }.joined(separator: ".")
        if extendedReferences && !owner.isEmpty {
            facts.declaredMembers.insert(owner + "." + spelling)
        }
        facts.declaredMembers.insert("." + spelling)
    }

    private func binds(_ name: String, parameters: FunctionParameterListSyntax) -> Bool {
        parameters.contains { identifier($0.secondName ?? $0.firstName) == name }
    }

    /// A bare call through a lexical parameter or local variable does not name a framework function.
    private func isBoundValue(_ name: String, at node: DeclReferenceExprSyntax) -> Bool {
        var ancestor = node.parent
        while let scope = ancestor {
            if let function = scope.as(FunctionDeclSyntax.self),
               binds(name, parameters: function.signature.parameterClause.parameters) { return true }
            if let initializer = scope.as(InitializerDeclSyntax.self),
               binds(name, parameters: initializer.signature.parameterClause.parameters) { return true }
            if let subscriptDecl = scope.as(SubscriptDeclSyntax.self),
               binds(name, parameters: subscriptDecl.parameterClause.parameters) { return true }
            if let accessor = scope.as(AccessorDeclSyntax.self) {
                let parameter = accessor.parameters?.name.text
                let kind = accessor.accessorSpecifier.text
                let implicit = kind == "set" || kind == "willSet" ? "newValue" : kind == "didSet" ? "oldValue" : nil
                if name == (parameter ?? implicit) { return true }
            }
            if let clause = scope.as(CatchClauseSyntax.self), clause.catchItems.isEmpty, name == "error" { return true }
            if let closure = scope.as(ClosureExprSyntax.self), let clause = closure.signature?.parameterClause {
                switch clause {
                case .simpleInput(let params):
                    if params.contains(where: { identifier($0.name) == name }) { return true }
                case .parameterClause(let params):
                    if params.parameters.contains(where: { identifier($0.secondName ?? $0.firstName) == name }) { return true }
                @unknown default: break
                }
            }
            if let conditional = scope.as(IfExprSyntax.self), node.position >= conditional.body.position,
               node.endPosition <= conditional.body.endPosition, conditionRoot(name, in: conditional.conditions).matched { return true }
            if let statements = scope.as(CodeBlockItemListSyntax.self) {
                for statement in statements {
                    if statement.endPosition <= node.position, let guardStmt = statement.item.as(GuardStmtSyntax.self),
                       conditionRoot(name, in: guardStmt.conditions).matched { return true }
                    if case .decl(let declaration) = statement.item {
                        if let function = declaration.as(FunctionDeclSyntax.self), identifier(function.name) == name {
                            return true
                        }
                        if statement.endPosition <= node.position, let variable = declaration.as(VariableDeclSyntax.self),
                           variable.bindings.contains(where: { $0.pattern.as(IdentifierPatternSyntax.self).flatMap { identifier($0.identifier) } == name }) {
                            return true
                        }
                    }
                }
            }
            ancestor = scope.parent
        }
        return false
    }

    /// A written type annotation can also be an opaque result type.
    private func annotationRoot(_ type: TypeSyntax) -> String? {
        if let opaque = type.as(SomeOrAnyTypeSyntax.self) { return annotationRoot(opaque.constraint) }
        if let array = type.as(ArrayTypeSyntax.self) {
            return "Array<" + (typePath(array.element) ?? "") + ">"
        }
        if type.is(DictionaryTypeSyntax.self) { return "Dictionary<>" }
        guard let path = typePath(type) else { return nil }
        if let simple = type.as(IdentifierTypeSyntax.self), ["Array", "Set"].contains(path),
           let arguments = simple.genericArgumentClause?.arguments, arguments.count == 1,
           let argument = arguments.first, case .type(let elementType) = argument.argument,
           let element = typePath(elementType) {
            return path + "<" + element + ">"
        }
        let specialized = type.as(IdentifierTypeSyntax.self)?.genericArgumentClause != nil
            || type.as(MemberTypeSyntax.self)?.genericArgumentClause != nil
        return specialized ? path + "<>" : path
    }

    private func propertyAnnotationRoot(_ type: TypeSyntax) -> String? {
        if let optional = type.as(OptionalTypeSyntax.self) {
            return annotationRoot(optional.wrappedType).map { $0 + "?" }
        }
        if let optional = type.as(ImplicitlyUnwrappedOptionalTypeSyntax.self) {
            return annotationRoot(optional.wrappedType).map { $0 + "!" }
        }
        return annotationRoot(type)
    }

    private func staticExpressionRoot(_ expression: ExprSyntax) -> String? {
        if let path = typePath(expression) { return path }
        if let access = expression.as(MemberAccessExprSyntax.self), let base = access.base {
            return typePath(base)
        }
        return nil
    }

    private func extensionType(at node: some SyntaxProtocol) -> String? {
        var ancestor = node.parent
        while let scope = ancestor {
            if let ext = scope.as(ExtensionDeclSyntax.self) { return typePath(ext.extendedType) }
            if scope.is(ClassDeclSyntax.self) || scope.is(StructDeclSyntax.self) || scope.is(ActorDeclSyntax.self) || scope.is(EnumDeclSyntax.self) { break }
            ancestor = scope.parent
        }
        return nil
    }

    private func expressionOrigin(_ expression: ExprSyntax, allowLocalMember: Bool = false) -> String? {
        if let cast = expression.as(AsExprSyntax.self) { return annotationRoot(cast.type) }
        if let sequence = expression.as(SequenceExprSyntax.self),
           let type = sequence.elements.last?.as(TypeExprSyntax.self),
           sequence.elements.dropLast().last?.is(UnresolvedAsExprSyntax.self) == true {
            return annotationRoot(type.type)
        }
        if expression.is(ArrayExprSyntax.self) { return "Array<>" }
        if expression.is(DictionaryExprSyntax.self) { return "Dictionary<>" }
        if let call = expression.as(FunctionCallExprSyntax.self) {
            if call.calledExpression.is(ArrayExprSyntax.self) { return "Array<>" }
            if call.calledExpression.is(DictionaryExprSyntax.self) { return "Dictionary<>" }
            if let type = typePath(call.calledExpression) { return type + ".." }
            if let member = call.calledExpression.as(MemberAccessExprSyntax.self), let base = member.base,
               let owner = deepReceiverRoot(base), let name = identifier(member.declName.baseName) {
                return owner + "." + name + labels(call) + "."
            }
            if let reference = call.calledExpression.as(DeclReferenceExprSyntax.self),
               let name = identifier(reference.baseName), !isBoundValue(name, at: reference),
               let owner = extensionType(at: reference) {
                return owner + "." + name + labels(call) + "."
            }
            return staticExpressionRoot(call.calledExpression).map { $0 + ".<result>." }
        }
        if let member = expression.as(MemberAccessExprSyntax.self), let base = member.base {
            if let type = typePath(base), let name = identifier(member.declName.baseName) {
                return type + "." + name + "."
            }
            if allowLocalMember { return receiverRoot(expression) }
        }
        return nil
    }

    private func conditionRoot(_ name: String, in conditions: ConditionElementListSyntax, before position: AbsolutePosition? = nil) -> (matched: Bool, root: String?) {
        for condition in conditions where position.map({ condition.endPosition <= $0 }) ?? true {
            if let binding = condition.condition.as(OptionalBindingConditionSyntax.self),
               binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text == name {
                let type = binding.typeAnnotation.flatMap { annotationRoot($0.type) }
                let origin = binding.initializer.flatMap { initializer in
                    if let call = initializer.value.as(FunctionCallExprSyntax.self), let type = typePath(call.calledExpression) { return type }
                    return expressionOrigin(initializer.value, allowLocalMember: true)
                }
                return (true, type ?? origin)
            }
        }
        return (false, nil)
    }

    private func bindingRoot(_ name: String, in variable: VariableDeclSyntax) -> (matched: Bool, root: String?) {
        for binding in variable.bindings where binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text == name {
            if let type = binding.typeAnnotation?.type { return (true, annotationRoot(type)) }
            return (true, binding.initializer.flatMap { expressionOrigin($0.value, allowLocalMember: !isMember(variable)) })
        }
        return (false, nil)
    }

    private func valueRoot(_ name: String, at node: some SyntaxProtocol) -> String? {
        var ancestor = node.parent
        while let scope = ancestor {
            let parameters = scope.as(FunctionDeclSyntax.self)?.signature.parameterClause.parameters
                ?? scope.as(InitializerDeclSyntax.self)?.signature.parameterClause.parameters
                ?? scope.as(SubscriptDeclSyntax.self)?.parameterClause.parameters
            if let parameter = parameters?.first(where: { ($0.secondName ?? $0.firstName).text == name }) {
                return annotationRoot(parameter.type)
            }
            if let statements = scope.as(CodeBlockItemListSyntax.self) {
                for statement in statements.reversed() where statement.endPosition <= node.position {
                    if let variable = statement.item.as(VariableDeclSyntax.self) {
                        let result = bindingRoot(name, in: variable)
                        if result.matched { return result.root }
                    }
                    if let guardStmt = statement.item.as(GuardStmtSyntax.self) {
                        let result = conditionRoot(name, in: guardStmt.conditions)
                        if result.matched { return result.root }
                    }
                }
            }
            if let guardStmt = scope.as(GuardStmtSyntax.self),
               node.position >= guardStmt.conditions.position && node.endPosition <= guardStmt.conditions.endPosition {
                let result = conditionRoot(name, in: guardStmt.conditions, before: node.position)
                if result.matched { return result.root }
            }
            if let conditional = scope.as(IfExprSyntax.self),
               node.position >= conditional.conditions.position && node.endPosition <= conditional.conditions.endPosition {
                let result = conditionRoot(name, in: conditional.conditions, before: node.position)
                if result.matched { return result.root }
            }
            if let conditional = scope.as(IfExprSyntax.self),
               node.position >= conditional.body.position && node.endPosition <= conditional.body.endPosition {
                let result = conditionRoot(name, in: conditional.conditions)
                if result.matched { return result.root }
            }
            if let members = scope.as(MemberBlockSyntax.self) {
                for member in members.members {
                    if let variable = member.decl.as(VariableDeclSyntax.self) {
                        let result = bindingRoot(name, in: variable)
                        if result.matched { return result.root }
                    }
                }
            }
            if let closure = scope.as(ClosureExprSyntax.self) {
                guard let clause = closure.signature?.parameterClause else {
                    if name == "$0" || name == "$1" {
                        return closureParameterRoot(closure, index: name == "$0" ? 0 : 1)
                    }
                    ancestor = scope.parent
                    continue
                }
                switch clause {
                case .simpleInput(let params):
                    if let parameter = params.firstIndex(where: { $0.name.text == name }) {
                        return closureParameterRoot(closure, index: params.distance(from: params.startIndex, to: parameter))
                    }
                case .parameterClause(let params):
                    if let parameter = params.parameters.first(where: { ($0.secondName ?? $0.firstName).text == name }) {
                        return parameter.type.flatMap(annotationRoot)
                    }
                @unknown default: break
                }
            }
            ancestor = scope.parent
        }
        return nil
    }

    /// Record a written receiver root separately from a static member path. The
    /// intermediate members can change the expression's type.
    private func receiverRoot(_ expression: ExprSyntax, allowMember: Bool = true) -> String? {
        if let path = typePath(expression) { return path }
        if let reference = expression.as(DeclReferenceExprSyntax.self) {
            if reference.baseName.text == "self" { return enclosingTypes.last?.last }
            let name = reference.baseName.text
            if let type = valueRoot(name, at: reference) { return type }
            if identifier(reference.baseName) != nil, !isBoundValue(name, at: reference) { return name }
            return nil
        }
        if let tuple = expression.as(TupleExprSyntax.self), tuple.elements.count == 1,
           let element = tuple.elements.first, element.label == nil {
            return receiverRoot(element.expression, allowMember: allowMember)
        }
        if expression.is(AsExprSyntax.self) || expression.is(SequenceExprSyntax.self) || expression.is(FunctionCallExprSyntax.self) {
            return expressionOrigin(expression)
        }
        if allowMember, let member = expression.as(MemberAccessExprSyntax.self), let base = member.base {
            let property = member.declName.baseName.text
            if base.as(DeclReferenceExprSyntax.self)?.baseName.text == "self" {
                return valueRoot(property, at: member) ?? property
            }
            if let owner = receiverRoot(base, allowMember: false), isCapitalized(owner) {
                let origin = owner.split(separator: ".").joined(separator: ".")
                let interveningResult = owner.hasSuffix("..") ? ".<result>" : ""
                return origin + interveningResult + "." + property + "."
            }
            if let owner = receiverRoot(base, allowMember: false) {
                if let path = deepReceiverRoot(base), isCapitalized(path) {
                    return path + "." + property + "."
                }
                return owner + "."
            }
        }
        if let optional = expression.as(OptionalChainingExprSyntax.self) { return receiverRoot(optional.expression, allowMember: allowMember) }
        return nil
    }

    private func deepReceiverRoot(_ expression: ExprSyntax) -> String? {
        if let root = receiverRoot(expression), isCapitalized(root) { return root.split(separator: ".").joined(separator: ".") }
        if let member = expression.as(MemberAccessExprSyntax.self), let base = member.base {
            guard let root = deepReceiverRoot(base), let property = identifier(member.declName.baseName) else { return nil }
            return root + "." + property
        }
        if let optional = expression.as(OptionalChainingExprSyntax.self) {
            return deepReceiverRoot(optional.expression)
        }
        if let reference = expression.as(DeclReferenceExprSyntax.self), let name = identifier(reference.baseName),
           !isBoundValue(name, at: reference), let owner = extensionType(at: reference) {
            return owner + "." + name
        }
        return nil
    }

    /// Keep a closure parameter's call context for a documented collection or
    /// an explicitly typed compile witness. The report checks the receiver type.
    private func closureParameterRoot(_ closure: ClosureExprSyntax, index: Int) -> String? {
        let argument = closure.parent?.as(LabeledExprSyntax.self)
        guard let call = argument?.parent?.parent?.as(FunctionCallExprSyntax.self)
                ?? closure.parent?.as(FunctionCallExprSyntax.self) else { return nil }
        if let member = call.calledExpression.as(MemberAccessExprSyntax.self), let base = member.base,
           let owner = deepReceiverRoot(base) {
            let name = member.declName.baseName.text
            if name == "first" && index == 0 { return owner + ".first." }
            if name == "forEach" && index == 0 || name == "sorted" && index < 2 {
                return owner + ".<element>."
            }
        }
        if let type = typePath(call.calledExpression), let argument,
           let position = call.arguments.firstIndex(where: { $0.id == argument.id }) {
            let offset = call.arguments.distance(from: call.arguments.startIndex, to: position)
            return type + ".init" + labels(call) + ".<closure" + String(offset) + ":" + String(index) + ">."
        }
        return nil
    }

    private func callbackArgumentRoot(_ argument: LabeledExprSyntax) -> String? {
        guard let arguments = argument.parent?.as(LabeledExprListSyntax.self),
              let call = arguments.parent?.as(FunctionCallExprSyntax.self),
              let callee = call.calledExpression.as(DeclReferenceExprSyntax.self),
              let index = arguments.firstIndex(where: { $0.id == argument.id }) else { return nil }
        var ancestor = call.parent
        while let scope = ancestor {
            if let function = scope.as(FunctionDeclSyntax.self),
               let parameter = function.signature.parameterClause.parameters.first(where: {
                   ($0.secondName ?? $0.firstName).text == callee.baseName.text
               }) {
                let type = parameter.type.as(AttributedTypeSyntax.self)?.baseType ?? parameter.type
                if let callback = type.as(FunctionTypeSyntax.self) {
                    let offset = arguments.distance(from: arguments.startIndex, to: index)
                    let inputs = Array(callback.parameters)
                    if offset < inputs.count { return annotationRoot(inputs[offset].type) }
                }
                return nil
            }
            ancestor = scope.parent
        }
        return nil
    }

    private func implicitRoot(_ node: MemberAccessExprSyntax) -> String? {
        let expression = call(of: node).map(Syntax.init) ?? Syntax(node)
        if let parameter = expression.parent?.as(InitializerClauseSyntax.self)?.parent?.as(FunctionParameterSyntax.self) {
            return annotationRoot(parameter.type)
        }
        if let binding = node.parent?.as(InitializerClauseSyntax.self)?.parent?.as(PatternBindingSyntax.self),
           let type = binding.typeAnnotation?.type { return annotationRoot(type) }
        var ancestor = node.parent
        while let scope = ancestor {
            if let sequence = scope.as(SequenceExprSyntax.self) {
                let elements = Array(sequence.elements)
                if elements.count == 3, elements[1].is(AssignmentExprSyntax.self),
                   let left = elements[0].as(MemberAccessExprSyntax.self), let base = left.base,
                   let receiver = receiverRoot(base), let property = identifier(left.declName.baseName) {
                    let origin = receiver.split(separator: ".").joined(separator: ".")
                    let intermediate = receiver.hasSuffix("..") ? ".<result>" : ""
                    return "=" + origin + intermediate + "." + property + "."
                }
            }
            if let argument = scope.as(LabeledExprSyntax.self) {
                if let root = callbackArgumentRoot(argument) { return root }
                if let attribute = argument.parent?.parent?.as(AttributeSyntax.self),
                   let type = typePath(attribute.attributeName) { return "&" + type }
                if let arguments = argument.parent?.as(LabeledExprListSyntax.self), arguments.count == 1,
                   let call = arguments.parent?.as(FunctionCallExprSyntax.self) {
                    if let type = typePath(call.calledExpression) { return "^" + type + ".init" + labels(call) }
                    if let member = call.calledExpression.as(MemberAccessExprSyntax.self),
                       let name = identifier(member.declName.baseName) { return "^" + name + labels(call) }
                }
                return nil
            }
            if let statement = scope.as(ReturnStmtSyntax.self),
               statement.expression?.id == (call(of: node)?.id ?? node.id) {
                var container = statement.parent
                while let parent = container {
                    if let function = parent.as(FunctionDeclSyntax.self), let type = function.signature.returnClause?.type {
                        if type.as(IdentifierTypeSyntax.self)?.name.text == "Self" || type.trimmedDescription == "Self" {
                            return enclosingTypes.last?.last
                        }
                        return annotationRoot(type)
                    }
                    if parent.is(ClosureExprSyntax.self) { return nil }
                    container = parent.parent
                }
            }
            if scope.is(SwitchCaseLabelSyntax.self) {
                var container = scope.parent
                while let parent = container {
                    if let switchExpr = parent.as(SwitchExprSyntax.self) { return receiverRoot(switchExpr.subject) }
                    container = parent.parent
                }
            }
            if scope.is(CodeBlockItemSyntax.self) { break }
            ancestor = scope.parent
        }
        return nil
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

    private func recordInheritance(_ name: String, _ clause: InheritanceClauseSyntax?) {
        guard extendedReferences, localDepth == 0, let clause else { return }
        facts.inheritedTypes[name, default: []].formUnion(clause.inheritedTypes.compactMap { typePath($0.type) })
    }

    private func recordTypeAttributes(_ name: String, _ attributes: AttributeListSyntax) {
        guard extendedReferences, localDepth == 0 else { return }
        facts.typeAttributes[name, default: []].formUnion(attributes.compactMap {
            $0.as(AttributeSyntax.self).flatMap { typePath($0.attributeName) }
        })
    }

    // MARK: declarations

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        recordInheritance(node.name.text, node.inheritanceClause)
        recordTypeAttributes(node.name.text, node.attributes)
        return enterType(node.name, node.genericParameterClause)
    }
    override func visitPost(_ node: ClassDeclSyntax) { leaveType() }
    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        recordInheritance(node.name.text, node.inheritanceClause)
        recordTypeAttributes(node.name.text, node.attributes)
        return enterType(node.name, node.genericParameterClause)
    }
    override func visitPost(_ node: StructDeclSyntax) { leaveType() }
    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
        recordInheritance(node.name.text, node.inheritanceClause)
        recordTypeAttributes(node.name.text, node.attributes)
        return enterType(node.name, node.genericParameterClause)
    }
    override func visitPost(_ node: EnumDeclSyntax) { leaveType() }
    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind {
        recordInheritance(node.name.text, node.inheritanceClause)
        recordTypeAttributes(node.name.text, node.attributes)
        return enterType(node.name, node.genericParameterClause)
    }
    override func visitPost(_ node: ActorDeclSyntax) { leaveType() }
    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind { enterType(node.name, nil) }
    override func visitPost(_ node: ProtocolDeclSyntax) { leaveType() }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        if let name = typePath(node.extendedType) { recordInheritance(name, node.inheritanceClause) }
        pushTypes(typePath(node.extendedType)?.split(separator: ".").map(String.init) ?? [])
        return .visitChildren
    }
    override func visitPost(_ node: ExtensionDeclSyntax) { popTypes() }

    override func visit(_ node: AssociatedTypeDeclSyntax) -> SyntaxVisitorContinueKind {
        _ = declareType(node.name)
        return .visitChildren
    }

    override func visit(_ node: TypeAliasDeclSyntax) -> SyntaxVisitorContinueKind {
        if let name = declareType(node.name), extendedReferences, localDepth == 0,
           let target = annotationRoot(node.initializer.value) {
            let owner = (enclosingTypes.flatMap { $0 } + [name]).joined(separator: ".")
            facts.propertyTypes[owner + ".<alias>", default: []].insert(target)
        }
        genericScopes.append(genericNames(node.genericParameterClause))
        return .visitChildren
    }
    override func visitPost(_ node: TypeAliasDeclSyntax) { genericScopes.removeLast() }

    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        if isMember(node), !isOverride(node.modifiers), let name = identifier(node.name) {
            let spelling = name + labels(node.signature.parameterClause)
            recordDeclaredMember(spelling)
            if extendedReferences, let result = node.signature.returnClause.flatMap({ propertyAnnotationRoot($0.type) }) {
                let owner = enclosingTypes.flatMap { $0 }.joined(separator: ".")
                if !owner.isEmpty { facts.propertyTypes[owner + "." + spelling, default: []].insert(result) }
            }
        } else if extendedReferences, !isMember(node), localDepth == 0, let name = identifier(node.name) {
            facts.declaredMembers.insert(name + labels(node.signature.parameterClause))
        }
        genericScopes.append(genericNames(node.genericParameterClause))
        return .visitChildren
    }
    override func visitPost(_ node: FunctionDeclSyntax) { genericScopes.removeLast() }

    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        if isMember(node), !isOverride(node.modifiers) {
            recordDeclaredMember("init" + labels(node.signature.parameterClause))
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
                    recordDeclaredMember(name)
                    if extendedReferences {
                        let owner = enclosingTypes.flatMap { $0 }.joined(separator: ".")
                        if !owner.isEmpty {
                            if let type = binding.typeAnnotation.flatMap({ propertyAnnotationRoot($0.type) }) ?? bindingRoot(name, in: node).root {
                                facts.propertyTypes[owner + "." + name, default: []].insert(type)
                            }
                            // A reference to synthesized backing storage can use the written
                            // wrapper type when there is a single type-shaped attribute.
                            let attributes = node.attributes.compactMap {
                                $0.as(AttributeSyntax.self).flatMap { typePath($0.attributeName) }
                            }.filter(isCapitalized)
                            if attributes.count == 1, let wrapper = attributes.first {
                                facts.propertyTypes[owner + "._" + name, default: []].insert(wrapper)
                            }
                        }
                    }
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
            recordDeclaredMember(name + (payload ?? ""))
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
        } else if extendedReferences {
            record(type: "#" + node.macroName.text)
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
        if extendedReferences, let name = identifier(node.baseName), isBoundValue(name, at: node) {
            return .visitChildren
        }
        if let name = identifier(node.baseName), isCapitalized(name) {
            var writtenType = name
            if extendedReferences, let call = call(of: node),
               let binding = call.parent?.as(InitializerClauseSyntax.self)?.parent?.as(PatternBindingSyntax.self),
               let annotation = binding.typeAnnotation.flatMap({ typePath($0.type) }),
               let owner = extensionType(at: node), annotation == owner + "." + name {
                writtenType = annotation
            }
            record(type: writtenType)
            if let call = call(of: node) {
                record(member: writtenType + ".init" + labels(call))
            }
        } else if extendedReferences, let name = identifier(node.baseName) {
            if let call = call(of: node) {
                record(member: (extensionType(at: node).map { $0 + "..." } ?? "") + name + labels(call))
            } else {
                if let owner = extensionType(at: node) {
                    record(member: "~" + owner + ".." + name)
                }
                if let access = node.parent?.as(MemberAccessExprSyntax.self), access.base?.id == node.id {
                    record(member: name)
                }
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
                let staticPath = node.base.flatMap { typePath($0) }
                let receiver = extendedReferences && staticPath == nil
                    ? (node.base.flatMap { receiverRoot($0) } ?? (node.base == nil ? implicitRoot(node) : nil)) : nil
                let deep = extendedReferences && staticPath == nil && receiver == nil
                    ? node.base.flatMap(deepReceiverRoot) : nil
                let prefix = staticPath ?? receiver.map { $0 + "." } ?? deep.map { $0 + ".." } ?? ""
                let implicit = extendedReferences && node.base == nil && receiver == nil ? "!" : ""
                record(member: implicit + prefix + "." + name + arguments)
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
