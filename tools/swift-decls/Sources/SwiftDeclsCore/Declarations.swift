// SPDX-License-Identifier: Apache-2.0
import SwiftParser
import SwiftSyntax

/// The tool cannot give an answer; the text names the input and what is wrong with it.
public struct Failure: Error, Equatable {
    public var message: String
    public init(_ message: String) {
        self.message = message
    }
}

/// A declaration that other modules can see, named as `api-docs` names symbols.
public struct Declaration: Codable, Equatable, Sendable {
    /// `Type.member(label:)`, with the enclosing types (or the extended type, as written) first.
    public var name: String
    /// type, typealias, associatedtype, func, init, subscript, var, case or macro.
    public var kind: String
    /// The line of the declared name.
    public var line: Int
    /// The enclosing types, empty at file scope.
    public var enclosing: String
}

/// A body of a public member that does nothing, or gives one literal, and says nothing about it.
public struct Stub: Codable, Equatable, Sendable {
    public var name: String
    /// `empty body` or `returns a literal`.
    public var what: String
    public var line: Int
}

/// The types a type or an extension of it names after its colon, as written.
public struct Inheritance: Codable, Equatable, Sendable {
    public var type: String
    public var inherits: [String]
    public var line: Int
}

public struct Comment: Codable, Equatable, Sendable {
    /// line (`//`), block (`/* */`), docLine (`///`) or docBlock (`/** */`).
    public var kind: String
    public var line: Int
    public var endLine: Int
    public var text: String
}

public struct FileReport: Codable, Equatable, Sendable {
    public var path: String
    public var declarations: [Declaration] = []
    public var stubs: [Stub] = []
    public var inheritance: [Inheritance] = []
    public var comments: [Comment] = []
}

public struct Report: Codable, Equatable, Sendable {
    /// The version of the format tools/swift-decls/README.md states.
    public var format = 1
    public var files: [FileReport] = []
}

/// The files of one module, given as (path, source); paths are only echoed.
public func scan(_ sources: [(path: String, source: String)]) throws -> Report {
    var trees: [(String, SourceFileSyntax)] = []
    for (path, source) in sources {
        let tree = Parser.parse(source: source)
        if tree.hasError {
            throw Failure("\(path): the parser reports syntax errors")
        }
        trees.append((path, tree))
    }
    var types = TypeTable()
    for (_, tree) in trees {
        types.collect(tree)
    }
    var report = Report()
    for (path, tree) in trees {
        var file = FileReport(path: path)
        let converter = SourceLocationConverter(fileName: path, tree: tree)
        var walker = Walker(converter: converter, types: types)
        walker.items(tree.statements.map(\.item), in: .fileScope)
        file.declarations = walker.declarations
        file.stubs = walker.stubs
        file.inheritance = walker.inheritance
        file.comments = comments(tree, converter)
        report.files.append(file)
    }
    return report
}

// MARK: - Access

enum Access {
    case open, `public`, `internal`, `private`, `package`, unwritten
}

func access(_ modifiers: DeclModifierListSyntax) -> Access {
    for modifier in modifiers where modifier.detail == nil {
        switch modifier.name.tokenKind {
        case .keyword(.open): return .open
        case .keyword(.public): return .public
        case .keyword(.internal): return .internal
        case .keyword(.private), .keyword(.fileprivate): return .private
        case .keyword(.package): return .package
        default: continue
        }
    }
    return .unwritten
}

/// Where a declaration stands: the names that qualify it and the access its members take.
struct Context {
    var path: [String]
    /// False when an enclosing type or extension is not public: nothing inside can be seen.
    var visible: Bool
    /// The access of a member that writes none: that of a public extension, a public protocol's
    /// requirements, a public enum's cases.
    var membersPublic: Bool

    static let fileScope = Context(path: [], visible: true, membersPublic: false)

    func isPublic(_ written: Access) -> Bool {
        guard visible else {
            return false
        }
        switch written {
        case .open, .public: return true
        case .unwritten: return membersPublic
        default: return false
        }
    }
}

func unquoted(_ text: String) -> String {
    text.count > 2 && text.hasPrefix("`") && text.hasSuffix("`") ? String(text.dropFirst().dropLast()) : text
}

/// The extended type as written, without generic arguments: `Subscribers.Demand`, `Array`, `[Int]`.
func typeName(_ type: TypeSyntax) -> String {
    if let simple = type.as(IdentifierTypeSyntax.self) {
        return unquoted(simple.name.text)
    }
    if let member = type.as(MemberTypeSyntax.self) {
        return typeName(member.baseType) + "." + unquoted(member.name.text)
    }
    return type.trimmedDescription
}

/// Whether each type the module declares is public, by its qualified name.
struct TypeTable {
    var publicity: [String: Bool] = [:]
    var roots: Set<String> = []

    mutating func collect(_ tree: SourceFileSyntax) {
        collect(tree.statements.compactMap { $0.item.as(DeclSyntax.self) }, path: [], visible: true, membersPublic: false)
    }

    private mutating func collect(_ decls: [DeclSyntax], path: [String], visible: Bool, membersPublic: Bool) {
        for decl in decls {
            if let config = decl.as(IfConfigDeclSyntax.self) {
                for clause in config.clauses {
                    collect(clauseDecls(clause), path: path, visible: visible, membersPublic: membersPublic)
                }
            } else if let (name, modifiers, members) = nominal(decl) {
                let context = Context(path: path, visible: visible, membersPublic: membersPublic)
                let isPublic = context.isPublic(access(modifiers))
                let qualified = (path + [name]).joined(separator: ".")
                publicity[qualified] = isPublic
                if path.isEmpty {
                    roots.insert(name)
                }
                collect(members.map(\.decl), path: path + [name], visible: isPublic, membersPublic: false)
            } else if let ext = decl.as(ExtensionDeclSyntax.self) {
                let extended = typeName(ext.extendedType)
                collect(ext.memberBlock.members.map(\.decl), path: [extended], visible: true, membersPublic: false)
            }
        }
    }

    /// Whether members of an extension of `name` can be public: false for a type of this module that is not.
    func extensible(_ name: String) -> Bool {
        if let known = publicity[name] {
            return known
        }
        let first = String(name.prefix { $0 != "." })
        return !roots.contains(first) || publicity[first] == true
    }
}

func nominal(_ decl: DeclSyntax) -> (String, DeclModifierListSyntax, MemberBlockItemListSyntax)? {
    if let d = decl.as(ClassDeclSyntax.self) { return (unquoted(d.name.text), d.modifiers, d.memberBlock.members) }
    if let d = decl.as(StructDeclSyntax.self) { return (unquoted(d.name.text), d.modifiers, d.memberBlock.members) }
    if let d = decl.as(EnumDeclSyntax.self) { return (unquoted(d.name.text), d.modifiers, d.memberBlock.members) }
    if let d = decl.as(ActorDeclSyntax.self) { return (unquoted(d.name.text), d.modifiers, d.memberBlock.members) }
    if let d = decl.as(ProtocolDeclSyntax.self) { return (unquoted(d.name.text), d.modifiers, d.memberBlock.members) }
    return nil
}

func clauseDecls(_ clause: IfConfigClauseSyntax) -> [DeclSyntax] {
    switch clause.elements {
    case .decls(let members): return members.map(\.decl)
    case .statements(let items): return items.compactMap { $0.item.as(DeclSyntax.self) }
    default: return []
    }
}

// MARK: - Declarations and stubs

struct Walker {
    let converter: SourceLocationConverter
    let types: TypeTable
    var declarations: [Declaration] = []
    var stubs: [Stub] = []
    var inheritance: [Inheritance] = []

    func line(_ token: TokenSyntax) -> Int {
        converter.location(for: token.positionAfterSkippingLeadingTrivia).line
    }

    mutating func items(_ items: [CodeBlockItemSyntax.Item], in context: Context) {
        decls(items.compactMap { $0.as(DeclSyntax.self) }, in: context)
    }

    mutating func decls(_ decls: [DeclSyntax], in context: Context) {
        for decl in decls {
            self.decl(decl, in: context)
        }
    }

    mutating func record(_ name: String, _ kind: String, _ token: TokenSyntax, _ context: Context) {
        declarations.append(Declaration(name: (context.path + [name]).joined(separator: "."), kind: kind, line: line(token),
                                        enclosing: context.path.joined(separator: ".")))
    }

    mutating func decl(_ decl: DeclSyntax, in context: Context) {
        if let config = decl.as(IfConfigDeclSyntax.self) {
            for clause in config.clauses {
                decls(clauseDecls(clause), in: context)
            }
            return
        }
        if let (name, modifiers, members) = nominal(decl) {
            let isPublic = context.isPublic(access(modifiers))
            let token = nameToken(decl)!
            if isPublic {
                record(name, "type", token, context)
            }
            inherit(qualified(name, context), decl, token)
            let isProtocol = decl.is(ProtocolDeclSyntax.self)
            let isEnum = decl.is(EnumDeclSyntax.self)
            let inner = Context(path: context.path + [name], visible: isPublic, membersPublic: isPublic && (isProtocol || isEnum))
            for member in members {
                // An enum's cases take its access; its other members do not.
                let memberContext = isEnum && !member.decl.is(EnumCaseDeclSyntax.self) && !member.decl.is(IfConfigDeclSyntax.self)
                    ? Context(path: inner.path, visible: isPublic, membersPublic: false) : inner
                self.decl(member.decl, in: memberContext)
            }
            return
        }
        if let ext = decl.as(ExtensionDeclSyntax.self) {
            let extended = typeName(ext.extendedType)
            let written = access(ext.modifiers)
            inherit(extended, decl, ext.extensionKeyword)
            let visible = types.extensible(extended) && (written == .unwritten || written == .public || written == .open)
            decls(ext.memberBlock.members.map(\.decl), in: Context(path: [extended], visible: visible, membersPublic: written == .public))
            return
        }
        if let f = decl.as(FunctionDeclSyntax.self) {
            guard context.isPublic(access(f.modifiers)) else { return }
            // An operator's parameters have no argument labels.
            let isOperator = f.name.tokenKind != .identifier(f.name.text)
            let name = unquoted(f.name.text) + labels(f.signature.parameterClause.parameters.map { isOperator ? "_" : $0.firstName.text })
            record(name, "func", f.name, context)
            if let body = f.body {
                check(body: body.statements, between: body.leftBrace, body.rightBrace, name: qualified(name, context), at: f.name,
                      commented: commented(Syntax(decl)))
            }
        } else if let i = decl.as(InitializerDeclSyntax.self) {
            guard context.isPublic(access(i.modifiers)) else { return }
            let name = "init" + labels(i.signature.parameterClause.parameters.map { $0.firstName.text })
            record(name, "init", i.initKeyword, context)
        } else if let s = decl.as(SubscriptDeclSyntax.self) {
            guard context.isPublic(access(s.modifiers)) else { return }
            // A subscript's parameter has an argument label only when it is written with two names.
            let name = "subscript" + labels(s.parameterClause.parameters.map { $0.secondName == nil ? "_" : $0.firstName.text })
            record(name, "subscript", s.subscriptKeyword, context)
            if let block = s.accessorBlock {
                check(accessors: block, name: qualified(name, context), at: s.subscriptKeyword, commented: commented(Syntax(decl)))
            }
        } else if let v = decl.as(VariableDeclSyntax.self) {
            guard context.isPublic(access(v.modifiers)) else { return }
            for binding in v.bindings {
                let names = identifiers(binding.pattern)
                for token in names {
                    record(unquoted(token.text), "var", token, context)
                }
                if let block = binding.accessorBlock, names.count == 1 {
                    check(accessors: block, name: qualified(unquoted(names[0].text), context), at: names[0], commented: commented(Syntax(decl)))
                }
            }
        } else if let c = decl.as(EnumCaseDeclSyntax.self) {
            guard context.isPublic(access(c.modifiers)) else { return }
            for element in c.elements {
                let parameters = element.parameterClause?.parameters.map { $0.firstName?.text ?? "_" }
                record(unquoted(element.name.text) + (parameters.map(labels) ?? ""), "case", element.name, context)
            }
        } else if let t = decl.as(TypeAliasDeclSyntax.self) {
            if context.isPublic(access(t.modifiers)) { record(unquoted(t.name.text), "typealias", t.name, context) }
        } else if let a = decl.as(AssociatedTypeDeclSyntax.self) {
            if context.isPublic(access(a.modifiers)) { record(unquoted(a.name.text), "associatedtype", a.name, context) }
        } else if let m = decl.as(MacroDeclSyntax.self) {
            if context.isPublic(access(m.modifiers)) { record(unquoted(m.name.text), "macro", m.name, context) }
        }
    }

    func qualified(_ name: String, _ context: Context) -> String {
        (context.path + [name]).joined(separator: ".")
    }

    mutating func inherit(_ type: String, _ decl: DeclSyntax, _ token: TokenSyntax) {
        let clause = decl.asProtocol(DeclGroupSyntax.self)?.inheritanceClause
        if let clause {
            inheritance.append(Inheritance(type: type, inherits: clause.inheritedTypes.map { typeName($0.type) }, line: line(token)))
        }
    }

    mutating func check(accessors block: AccessorBlockSyntax, name: String, at token: TokenSyntax, commented: Bool) {
        switch block.accessors {
        case .getter(let items):
            check(body: items, between: block.leftBrace, block.rightBrace, name: name, at: token, commented: commented)
        case .accessors(let list):
            for accessor in list {
                guard let body = accessor.body else { continue }
                let label = accessor.accessorSpecifier.text
                check(body: body.statements, between: body.leftBrace, body.rightBrace, name: name + " (" + label + ")", at: accessor.accessorSpecifier,
                      commented: commented || hasComment(accessor.leadingTrivia))
            }
        @unknown default:
            stubs.append(Stub(name: name, what: "accessors of a kind this tool does not know", line: line(token)))
        }
    }

    /// A body is a silent stub when neither it nor its declaration holds a comment and it has either no
    /// statement or a single literal it gives back.
    mutating func check(body: CodeBlockItemListSyntax, between left: TokenSyntax, _ right: TokenSyntax, name: String, at token: TokenSyntax,
                        commented: Bool) {
        if commented || hasComment(left.trailingTrivia) || hasComment(right.leadingTrivia)
            || body.tokens(viewMode: .sourceAccurate).contains(where: { hasComment($0.leadingTrivia) || hasComment($0.trailingTrivia) }) {
            return
        }
        if body.isEmpty {
            stubs.append(Stub(name: name, what: "empty body", line: line(token)))
        } else if body.count == 1, let only = body.first {
            var given: ExprSyntax?
            if let statement = only.item.as(ReturnStmtSyntax.self) {
                given = statement.expression
            } else {
                given = only.item.as(ExprSyntax.self)
            }
            if let given, isLiteral(given) {
                stubs.append(Stub(name: name, what: "returns a literal", line: line(token)))
            }
        }
    }
}

/// A comment before the declaration (its documentation among them) or after it on its last line.
func commented(_ decl: Syntax) -> Bool {
    hasComment(decl.leadingTrivia) || hasComment(decl.trailingTrivia)
}

func nameToken(_ decl: DeclSyntax) -> TokenSyntax? {
    decl.as(ClassDeclSyntax.self)?.name ?? decl.as(StructDeclSyntax.self)?.name ?? decl.as(EnumDeclSyntax.self)?.name
        ?? decl.as(ActorDeclSyntax.self)?.name ?? decl.as(ProtocolDeclSyntax.self)?.name
}

func labels(_ names: [String]) -> String {
    "(" + names.map { unquoted($0) + ":" }.joined() + ")"
}

func identifiers(_ pattern: PatternSyntax) -> [TokenSyntax] {
    if let identifier = pattern.as(IdentifierPatternSyntax.self) {
        return [identifier.identifier]
    }
    if let tuple = pattern.as(TuplePatternSyntax.self) {
        return tuple.elements.flatMap { identifiers($0.pattern) }
    }
    return []
}

func hasComment(_ trivia: Trivia) -> Bool {
    trivia.contains { piece in
        switch piece {
        case .lineComment, .blockComment, .docLineComment, .docBlockComment: return true
        default: return false
        }
    }
}

/// nil, a Boolean, a number (with a sign), a string without interpolation, an empty array or dictionary.
func isLiteral(_ expression: ExprSyntax) -> Bool {
    if expression.is(NilLiteralExprSyntax.self) || expression.is(BooleanLiteralExprSyntax.self)
        || expression.is(IntegerLiteralExprSyntax.self) || expression.is(FloatLiteralExprSyntax.self) {
        return true
    }
    if let prefix = expression.as(PrefixOperatorExprSyntax.self) {
        return prefix.operator.text == "-" && (prefix.expression.is(IntegerLiteralExprSyntax.self) || prefix.expression.is(FloatLiteralExprSyntax.self))
    }
    if let string = expression.as(StringLiteralExprSyntax.self) {
        return string.segments.allSatisfy { $0.is(StringSegmentSyntax.self) }
    }
    if let array = expression.as(ArrayExprSyntax.self) {
        return array.elements.isEmpty
    }
    if let dictionary = expression.as(DictionaryExprSyntax.self) {
        if case .colon = dictionary.content {
            return true
        }
        return false
    }
    return false
}

// MARK: - Comments

func comments(_ tree: SourceFileSyntax, _ converter: SourceLocationConverter) -> [Comment] {
    var found: [Comment] = []
    func read(_ trivia: Trivia, from start: AbsolutePosition) {
        var position = start
        for piece in trivia {
            let kind: String?
            let text: String
            switch piece {
            case .lineComment(let t): (kind, text) = ("line", t)
            case .blockComment(let t): (kind, text) = ("block", t)
            case .docLineComment(let t): (kind, text) = ("docLine", t)
            case .docBlockComment(let t): (kind, text) = ("docBlock", t)
            default: (kind, text) = (nil, "")
            }
            let end = position + piece.sourceLength
            if let kind {
                let first = converter.location(for: position).line
                let last = converter.location(for: AbsolutePosition(utf8Offset: end.utf8Offset - 1)).line
                found.append(Comment(kind: kind, line: first, endLine: last, text: text))
            }
            position = end
        }
    }
    for token in tree.tokens(viewMode: .sourceAccurate) {
        read(token.leadingTrivia, from: token.position)
        read(token.trailingTrivia, from: token.endPositionBeforeTrailingTrivia)
    }
    return found
}
