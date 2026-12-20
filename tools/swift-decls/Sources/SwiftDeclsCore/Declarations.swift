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
    /// False for declarations omitted by the default compiler symbol graph.
    public var graphVisible: Bool = true
    /// True when a body consists solely of a call to nashiUnimplemented.
    public var traps: Bool = false
    /// True for a class declaration, whose first inherited type may be its superclass.
    public var isClass: Bool = false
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
    public var unremovedAppleLanguages: [Int] = []
}

public struct Report: Codable, Equatable, Sendable {
    /// The version of the format tools/swift-decls/README.md states.
    public var format = 6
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
    let types = TypeTable(trees.map(\.1))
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
        let domainVisitor = ArgumentDomainVisitor(converter: converter)
        domainVisitor.walk(tree)
        file.unremovedAppleLanguages = domainVisitor.lines.sorted()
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
    var graphVisible: Bool

    static let fileScope = Context(path: [], visible: true, membersPublic: false)

    init(path: [String], visible: Bool, membersPublic: Bool, graphVisible: Bool = true) {
        self.path = path
        self.visible = visible
        self.membersPublic = membersPublic
        self.graphVisible = graphVisible
    }

    /// The members of an extension: seen when the extended type can be and the extension is not
    /// written with a narrower access; public without a written access in a `public extension`.
    init(extension ext: ExtensionDeclSyntax, types: TypeTable) {
        let extended = typeName(ext.extendedType)
        let written = access(ext.modifiers)
        self.init(path: [extended], visible: types.extensible(extended) && (written == .unwritten || written == .public || written == .open),
                  membersPublic: written == .public,
                  graphVisible: types.graphVisible(extended) && !graphHiddenAttributes(ext.attributes))
    }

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
    var graphPublicity: [String: Bool] = [:]
    var roots: Set<String> = []

    /// A type declared in an extension is public only if the extended type is, which a later file may
    /// declare: the files are read again until no answer changes (one round per level of nesting).
    init(_ trees: [SourceFileSyntax]) {
        var previous: [String: Bool]?
        var previousGraph: [String: Bool]?
        while previous != publicity || previousGraph != graphPublicity {
            previous = publicity
            previousGraph = graphPublicity
            for tree in trees {
                collect(tree.statements.compactMap { $0.item.as(DeclSyntax.self) }, in: .fileScope)
            }
        }
    }

    private mutating func collect(_ decls: [DeclSyntax], in context: Context) {
        for decl in decls {
            if let config = decl.as(IfConfigDeclSyntax.self) {
                for clause in config.clauses {
                    collect(clauseDecls(clause), in: context)
                }
            } else if let (name, modifiers, members) = nominal(decl) {
                let isPublic = context.isPublic(access(modifiers))
                let qualified = (context.path + [name]).joined(separator: ".")
                publicity[qualified] = isPublic
                let graphVisible = context.graphVisible && !graphHiddenName(name) && !graphHiddenDeclaration(decl)
                graphPublicity[qualified] = graphVisible
                if context.path.isEmpty {
                    roots.insert(name)
                }
                collect(members.map(\.decl), in: Context(path: context.path + [name], visible: isPublic,
                                                         membersPublic: false, graphVisible: graphVisible))
            } else if let ext = decl.as(ExtensionDeclSyntax.self) {
                let context = Context(extension: ext, types: self)
                collect(ext.memberBlock.members.map(\.decl), in: context)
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

    func graphVisible(_ name: String) -> Bool {
        if let known = graphPublicity[name] { return known }
        let components = name.split(separator: ".").map(String.init)
        return !components.contains(where: graphHiddenName) &&
            (components.first.flatMap { graphPublicity[$0] } ?? true)
    }
}

func graphHiddenName(_ name: String) -> Bool {
    name.hasPrefix("_") && name != "_"
}

func graphHiddenAttributes(_ attributes: AttributeListSyntax) -> Bool {
    for element in attributes {
        guard let attribute = element.as(AttributeSyntax.self) else { continue }
        if attribute.attributeName.trimmedDescription == "_spi" { return true }
        if attribute.attributeName.trimmedDescription == "available",
           case .availability(let arguments) = attribute.arguments,
           let platform = arguments.first?.argument.trimmedDescription,
           ["*", "iOS", "anyAppleOS"].contains(platform),
           arguments.contains(where: { $0.argument.trimmedDescription == "unavailable" }) {
            return true
        }
    }
    return false
}

func graphHiddenDeclaration(_ declaration: DeclSyntax) -> Bool {
    if let attributes = declaration.asProtocol(WithAttributesSyntax.self)?.attributes,
       graphHiddenAttributes(attributes) { return true }
    let parameters: FunctionParameterListSyntax?
    if let function = declaration.as(FunctionDeclSyntax.self) {
        parameters = function.signature.parameterClause.parameters
    } else if let initializer = declaration.as(InitializerDeclSyntax.self) {
        parameters = initializer.signature.parameterClause.parameters
    } else if let subscriptDecl = declaration.as(SubscriptDeclSyntax.self) {
        parameters = subscriptDecl.parameterClause.parameters
    } else {
        parameters = nil
    }
    return parameters?.contains(where: { graphHiddenName(unquoted($0.firstName.text)) ||
        $0.secondName.map { graphHiddenName(unquoted($0.text)) } == true }) == true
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

    func traps(_ items: CodeBlockItemListSyntax) -> Bool {
        guard items.count == 1, let item = items.first else { return false }
        let expression = item.item.as(ReturnStmtSyntax.self)?.expression ?? item.item.as(ExprSyntax.self)
        guard let call = expression?.as(FunctionCallExprSyntax.self) else { return false }
        if let reference = call.calledExpression.as(DeclReferenceExprSyntax.self) {
            return reference.baseName.text == "nashiUnimplemented"
        }
        return call.calledExpression.as(MemberAccessExprSyntax.self)?.declName.baseName.text == "nashiUnimplemented"
    }

    func traps(_ block: AccessorBlockSyntax?) -> Bool {
        guard let block else { return false }
        switch block.accessors {
        case .getter(let items): return traps(items)
        case .accessors(let list): return list.contains { $0.body.map { traps($0.statements) } ?? false }
        @unknown default: return false
        }
    }

    mutating func record(_ name: String, _ kind: String, _ token: TokenSyntax, _ context: Context, _ decl: DeclSyntax, traps: Bool = false) {
        declarations.append(Declaration(name: (context.path + [name]).joined(separator: "."), kind: kind, line: line(token),
                                        enclosing: context.path.joined(separator: "."),
                                        graphVisible: context.graphVisible && !graphHiddenName(name) && !graphHiddenDeclaration(decl), traps: traps,
                                        isClass: decl.is(ClassDeclSyntax.self)))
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
                record(name, "type", token, context, decl)
            }
            inherit(qualified(name, context), decl, token)
            let isProtocol = decl.is(ProtocolDeclSyntax.self)
            let isEnum = decl.is(EnumDeclSyntax.self)
            let inner = Context(path: context.path + [name], visible: isPublic, membersPublic: isPublic && (isProtocol || isEnum),
                                graphVisible: context.graphVisible && !graphHiddenName(name) && !graphHiddenDeclaration(decl))
            for member in members {
                // An enum's cases take its access; its other members do not.
                let memberContext = isEnum && !member.decl.is(EnumCaseDeclSyntax.self) && !member.decl.is(IfConfigDeclSyntax.self)
                    ? Context(path: inner.path, visible: isPublic, membersPublic: false, graphVisible: inner.graphVisible) : inner
                self.decl(member.decl, in: memberContext)
            }
            return
        }
        if let ext = decl.as(ExtensionDeclSyntax.self) {
            inherit(typeName(ext.extendedType), decl, ext.extensionKeyword)
            decls(ext.memberBlock.members.map(\.decl), in: Context(extension: ext, types: types))
            return
        }
        if let f = decl.as(FunctionDeclSyntax.self) {
            guard context.isPublic(access(f.modifiers)) else { return }
            // An operator's parameters have no argument labels.
            let isOperator = f.name.tokenKind != .identifier(f.name.text)
            let name = unquoted(f.name.text) + labels(f.signature.parameterClause.parameters.map { isOperator ? "_" : $0.firstName.text })
            record(name, "func", f.name, context, decl, traps: f.body.map { traps($0.statements) } ?? false)
            if let body = f.body {
                check(body: body.statements, between: body.leftBrace, body.rightBrace, name: qualified(name, context), at: f.name,
                      sourced: sourced(Syntax(decl)))
            }
        } else if let i = decl.as(InitializerDeclSyntax.self) {
            guard context.isPublic(access(i.modifiers)) else { return }
            let name = "init" + labels(i.signature.parameterClause.parameters.map { $0.firstName.text })
            record(name, "init", i.initKeyword, context, decl, traps: i.body.map { traps($0.statements) } ?? false)
        } else if let s = decl.as(SubscriptDeclSyntax.self) {
            guard context.isPublic(access(s.modifiers)) else { return }
            // A subscript's parameter has an argument label only when it is written with two names.
            let name = "subscript" + labels(s.parameterClause.parameters.map { $0.secondName == nil ? "_" : $0.firstName.text })
            record(name, "subscript", s.subscriptKeyword, context, decl, traps: traps(s.accessorBlock))
            if let block = s.accessorBlock {
                check(accessors: block, name: qualified(name, context), at: s.subscriptKeyword, sourced: sourced(Syntax(decl)))
            }
        } else if let v = decl.as(VariableDeclSyntax.self) {
            guard context.isPublic(access(v.modifiers)) else { return }
            for binding in v.bindings {
                let names = identifiers(binding.pattern)
                for token in names {
                    record(unquoted(token.text), "var", token, context, decl, traps: traps(binding.accessorBlock))
                }
                if let block = binding.accessorBlock, names.count == 1 {
                    check(accessors: block, name: qualified(unquoted(names[0].text), context), at: names[0], sourced: sourced(Syntax(decl)))
                }
            }
        } else if let c = decl.as(EnumCaseDeclSyntax.self) {
            guard context.isPublic(access(c.modifiers)) else { return }
            for element in c.elements {
                let parameters = element.parameterClause?.parameters.map { $0.firstName?.text ?? "_" }
                record(unquoted(element.name.text) + (parameters.map(labels) ?? ""), "case", element.name, context, decl)
            }
        } else if let t = decl.as(TypeAliasDeclSyntax.self) {
            if context.isPublic(access(t.modifiers)) { record(unquoted(t.name.text), "typealias", t.name, context, decl) }
        } else if let a = decl.as(AssociatedTypeDeclSyntax.self) {
            if context.isPublic(access(a.modifiers)) { record(unquoted(a.name.text), "associatedtype", a.name, context, decl) }
        } else if let m = decl.as(MacroDeclSyntax.self) {
            if context.isPublic(access(m.modifiers)) { record(unquoted(m.name.text), "macro", m.name, context, decl) }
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

    mutating func check(accessors block: AccessorBlockSyntax, name: String, at token: TokenSyntax, sourced: Bool) {
        switch block.accessors {
        case .getter(let items):
            check(body: items, between: block.leftBrace, block.rightBrace, name: name, at: token, sourced: sourced)
        case .accessors(let list):
            for accessor in list {
                guard let body = accessor.body else { continue }
                let label = accessor.accessorSpecifier.text
                check(body: body.statements, between: body.leftBrace, body.rightBrace, name: name + " (" + label + ")", at: accessor.accessorSpecifier,
                      sourced: sourced || citesSource(adjacent(accessor.leadingTrivia)))
            }
        @unknown default:
            stubs.append(Stub(name: name, what: "accessors of a kind this tool does not know", line: line(token)))
        }
    }

    /// A body is a silent stub when it has either no statement or a single literal it gives back, and
    /// no comment in it or on its declaration names where that answer comes from.
    mutating func check(body: CodeBlockItemListSyntax, between left: TokenSyntax, _ right: TokenSyntax, name: String, at token: TokenSyntax,
                        sourced: Bool) {
        if sourced || citesSource(left.trailingTrivia) || citesSource(right.leadingTrivia)
            || body.tokens(viewMode: .sourceAccurate).contains(where: { citesSource($0.leadingTrivia) || citesSource($0.trailingTrivia) }) {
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

/// Whether the comments right before the declaration (its documentation among them) or after it on
/// its last line name a source.
func sourced(_ decl: Syntax) -> Bool {
    citesSource(adjacent(decl.leadingTrivia)) || citesSource(decl.trailingTrivia)
}

/// The part of leading trivia after its last blank line: the comments that end right before the token.
func adjacent(_ trivia: Trivia) -> Trivia {
    var kept: [TriviaPiece] = []
    var lineIsBlank = false
    for piece in trivia.reversed() {
        switch piece {
        case .newlines(let n), .carriageReturns(let n), .carriageReturnLineFeeds(let n):
            if n > 1 || lineIsBlank {
                return Trivia(pieces: kept.reversed())
            }
            lineIsBlank = true
        case .spaces, .tabs:
            break
        default:
            lineIsBlank = false
        }
        kept.append(piece)
    }
    return Trivia(pieces: kept.reversed())
}

/// A comment names a source when it gives a decision of a spec memo (`D26`), a memo under
/// `docs/spec/`, or a page of developer.apple.com.
func citesSource(_ trivia: Trivia) -> Bool {
    trivia.contains { piece in
        switch piece {
        case .lineComment(let text), .blockComment(let text), .docLineComment(let text), .docBlockComment(let text):
            return text.contains(#/\bD[0-9]+\b|docs/spec/[^\s)]+\.md|https://developer\.apple\.com/\S+/#)
        default:
            return false
        }
    }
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
