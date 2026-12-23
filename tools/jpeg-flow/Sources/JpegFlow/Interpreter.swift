// SPDX-License-Identifier: Apache-2.0
// Runs a probe's source over origins of pixels in place of values: every branch is taken, every
// loop twice, every call of a function of the probe again with its arguments.
import SwiftSyntax

struct Function {
    let parameters: [(name: String, fallback: ExprSyntax?)]
    let body: CodeBlockItemListSyntax
    let scope: Scope
}

final class Scope {
    var values: [String: Value] = [:]
    let parent: Scope?

    init(_ parent: Scope?) { self.parent = parent }

    func owner(_ name: String) -> Scope? { values[name] != nil ? self : parent?.owner(name) }
    subscript(name: String) -> Value? { owner(name)?.values[name] }
}

/// What the records of one key hold.
struct Record {
    let key: Pattern
    var flags: Flags
}

final class Interpreter {
    private(set) var records: [Record] = []
    /// The files the probe writes, whichever their names.
    private let files = Cell()
    /// The contexts that drawing without a context goes to.
    private var current: [Cell] = []
    private var running: [SyntaxIdentifier] = []
    private var returns: [Value] = []
    /// The parameters of the function run last, as it left them; nil when it was not run.
    private var left: [Value]?

    func run(_ file: SourceFileSyntax) {
        let global = Scope(nil)
        _ = block(file.statements, global)
        for item in file.statements {
            if let function = item.item.as(FunctionDeclSyntax.self), function.name.text.hasPrefix("probe_"),
               let value = global[function.name.text]?.functions.first {
                _ = apply(value, [Value.plain])
            }
        }
    }

    // MARK: statements

    /// The value of the block's last expression, which is what a one-expression body returns.
    private func block(_ items: CodeBlockItemListSyntax, _ scope: Scope) -> Value {
        for item in items {
            if let function = item.item.as(FunctionDeclSyntax.self), let body = function.body {
                var value = Value()
                value.functions = [Function(parameters: function.signature.parameterClause.parameters.map {
                    (($0.secondName ?? $0.firstName).text, $0.defaultValue?.value)
                }, body: body.statements, scope: scope)]
                scope.values[function.name.text] = value
            }
        }
        var last = Value()
        for item in items {
            last = Value()
            switch item.item {
            case .decl(let decl): declare(decl, scope)
            case .stmt(let stmt): statement(stmt, scope)
            case .expr(let expr): last = evaluate(expr, scope)
            @unknown default: break
            }
        }
        return last
    }

    private func nested(_ items: CodeBlockItemListSyntax, _ scope: Scope) -> Value {
        block(items, Scope(scope))
    }

    private func declare(_ decl: DeclSyntax, _ scope: Scope) {
        guard let variable = decl.as(VariableDeclSyntax.self) else { return }
        for binding in variable.bindings {
            var value = binding.initializer.map { evaluate($0.value, scope) } ?? Value()
            if binding.typeAnnotation?.type.is(ArrayTypeSyntax.self) == true
                || binding.typeAnnotation?.type.is(DictionaryTypeSyntax.self) == true {
                value.isCollection = true
            }
            bind(binding.pattern, value, scope)
        }
    }

    private func bind(_ pattern: PatternSyntax, _ value: Value, _ scope: Scope) {
        if let name = pattern.as(IdentifierPatternSyntax.self) {
            scope.values[name.identifier.text] = value
        } else if let tuple = pattern.as(TuplePatternSyntax.self) {
            for element in tuple.elements { bind(element.pattern, value, scope) }
        } else if let binding = pattern.as(ValueBindingPatternSyntax.self) {
            bind(binding.pattern, value, scope)
        } else if let expression = pattern.as(ExpressionPatternSyntax.self) {
            for name in expression.expression.tokens(viewMode: .sourceAccurate) {
                if case .identifier(let text) = name.tokenKind { scope.values[text] = value }
            }
        }
    }

    private func statement(_ stmt: StmtSyntax, _ scope: Scope) {
        if let expression = stmt.as(ExpressionStmtSyntax.self) {
            _ = evaluate(expression.expression, scope)
        } else if let result = stmt.as(ReturnStmtSyntax.self) {
            if let expression = result.expression { returns.append(evaluate(expression, scope)) }
        } else if let guarded = stmt.as(GuardStmtSyntax.self) {
            _ = nested(guarded.body.statements, scope)
            conditions(guarded.conditions, scope)
        } else if let loop = stmt.as(ForStmtSyntax.self) {
            let sequence = evaluate(loop.sequence, scope)
            var element = sequence
            element.isCollection = false
            let inner = Scope(scope)
            if let tuple = loop.pattern.as(TuplePatternSyntax.self), tuple.elements.count == 2,
               loop.sequence.as(FunctionCallExprSyntax.self)?.calledExpression
                   .as(MemberAccessExprSyntax.self)?.declName.baseName.text == "enumerated" {
                bind(tuple.elements.first!.pattern, .plain, inner)
                bind(tuple.elements.last!.pattern, element, inner)
            } else {
                bind(loop.pattern, element, inner)
            }
            for _ in 0..<2 { _ = nested(loop.body.statements, inner) }
        } else if let loop = stmt.as(WhileStmtSyntax.self) {
            let inner = Scope(scope)
            conditions(loop.conditions, inner)
            for _ in 0..<2 { _ = nested(loop.body.statements, inner) }
        } else if let loop = stmt.as(RepeatStmtSyntax.self) {
            for _ in 0..<2 { _ = nested(loop.body.statements, scope) }
        } else if let attempt = stmt.as(DoStmtSyntax.self) {
            _ = nested(attempt.body.statements, scope)
            for clause in attempt.catchClauses { _ = nested(clause.body.statements, scope) }
        } else if let deferred = stmt.as(DeferStmtSyntax.self) {
            _ = nested(deferred.body.statements, scope)
        } else {
            for child in stmt.children(viewMode: .sourceAccurate) {
                if let expression = child.as(ExprSyntax.self) { _ = evaluate(expression, scope) }
            }
        }
    }

    private func conditions(_ list: ConditionElementListSyntax, _ scope: Scope) {
        for element in list {
            switch element.condition {
            case .expression(let expression): _ = evaluate(expression, scope)
            case .optionalBinding(let binding):
                let value: Value
                if let initializer = binding.initializer {
                    value = evaluate(initializer.value, scope)
                } else {
                    value = binding.pattern.as(IdentifierPatternSyntax.self).flatMap { scope[$0.identifier.text] } ?? Value()
                }
                bind(binding.pattern, value, scope)
            case .matchingPattern(let matching):
                bind(matching.pattern, evaluate(matching.initializer.value, scope), scope)
            default: break
            }
        }
    }

    // MARK: expressions

    func evaluate(_ expression: ExprSyntax, _ scope: Scope) -> Value {
        if let name = expression.as(DeclReferenceExprSyntax.self) {
            return scope[name.baseName.text] ?? .plain
        }
        if expression.is(IntegerLiteralExprSyntax.self) || expression.is(FloatLiteralExprSyntax.self)
            || expression.is(BooleanLiteralExprSyntax.self) {
            return Value(flags: .constant)
        }
        if expression.is(NilLiteralExprSyntax.self) { return Value() }
        if let string = expression.as(StringLiteralExprSyntax.self) { return literal(string, scope) }
        if let array = expression.as(ArrayExprSyntax.self) { return list(array, scope) }
        if let dictionary = expression.as(DictionaryExprSyntax.self) {
            var values: [Value] = []
            if case .elements(let elements) = dictionary.content {
                for element in elements {
                    _ = evaluate(element.key, scope)
                    values.append(evaluate(element.value, scope))
                }
            }
            var result = Value.combined(values, keepingPlain: true)
            result.isCollection = true
            return result
        }
        if let tuple = expression.as(TupleExprSyntax.self) {
            let values = tuple.elements.map { evaluate($0.expression, scope) }
            return values.count == 1 ? values[0] : Value.combined(values, keepingPlain: true)
        }
        if let sequence = expression.as(SequenceExprSyntax.self) { return operators(Array(sequence.elements), scope) }
        if let call = expression.as(FunctionCallExprSyntax.self) { return invocation(call, scope) }
        if let access = expression.as(MemberAccessExprSyntax.self) { return member(access, scope) }
        if let subscripted = expression.as(SubscriptCallExprSyntax.self) {
            for argument in subscripted.arguments { _ = evaluate(argument.expression, scope) }
            var result = evaluate(subscripted.calledExpression, scope)
            result.isCollection = false
            return Self.element(result)
        }
        if let closure = expression.as(ClosureExprSyntax.self) {
            var value = Value()
            value.functions = [function(closure, scope)]
            return value
        }
        if let branch = expression.as(IfExprSyntax.self) { return conditional(branch, scope) }
        if let choice = expression.as(SwitchExprSyntax.self) {
            _ = evaluate(choice.subject, scope)
            var values: [Value] = []
            for clause in choice.cases {
                if case .switchCase(let item) = clause { values.append(nested(item.statements, scope)) }
            }
            return Value.combined(values, keepingPlain: true)
        }
        if let wrapped = expression.as(ForceUnwrapExprSyntax.self) { return evaluate(wrapped.expression, scope) }
        if let wrapped = expression.as(OptionalChainingExprSyntax.self) { return evaluate(wrapped.expression, scope) }
        if let wrapped = expression.as(TryExprSyntax.self) { return evaluate(wrapped.expression, scope) }
        if let wrapped = expression.as(AwaitExprSyntax.self) { return evaluate(wrapped.expression, scope) }
        if let wrapped = expression.as(InOutExprSyntax.self) { return evaluate(wrapped.expression, scope) }
        if let wrapped = expression.as(PrefixOperatorExprSyntax.self) { return evaluate(wrapped.expression, scope) }
        if let wrapped = expression.as(PostfixOperatorExprSyntax.self) { return evaluate(wrapped.expression, scope) }
        if let cast = expression.as(AsExprSyntax.self) { return evaluate(cast.expression, scope) }
        var values: [Value] = []
        for child in expression.children(viewMode: .sourceAccurate) {
            if let inner = child.as(ExprSyntax.self) { values.append(evaluate(inner, scope)) }
        }
        return Value.combined(values)
    }

    /// What is read from a pointer is a copy, which writing through it does not reach.
    private static func element(_ value: Value) -> Value {
        if !value.isBuffer { return value }
        var copy = value.resolved
        copy.cells = []
        copy.isBuffer = false
        return copy
    }

    private func conditional(_ branch: IfExprSyntax, _ scope: Scope) -> Value {
        let inner = Scope(scope)
        conditions(branch.conditions, inner)
        var values = [nested(branch.body.statements, inner)]
        switch branch.elseBody {
        case .ifExpr(let next): values.append(conditional(next, scope))
        case .codeBlock(let other): values.append(nested(other.statements, scope))
        case nil: break
        @unknown default: break
        }
        return Value.combined(values, keepingPlain: true)
    }

    private func literal(_ string: StringLiteralExprSyntax, _ scope: Scope) -> Value {
        var patterns: [Pattern] = [[]]
        for segment in string.segments {
            if let text = segment.as(StringSegmentSyntax.self) {
                patterns = Self.join(patterns, [[text.content.text]])
            } else if let code = segment.as(ExpressionSegmentSyntax.self), let first = code.expressions.first {
                let value = evaluate(first.expression, scope).resolved
                patterns = Self.join(patterns, value.strings)
            }
        }
        var result = Value.plain
        result.strings = patterns
        return result
    }

    /// Every string of `heads` followed by every one of `tails`; an unknown part where there is none, and
    /// where there would be more than a few.
    private static func join(_ heads: [Pattern], _ tails: [Pattern]) -> [Pattern] {
        let ends = tails.isEmpty || heads.count * tails.count > 24 ? [[nil]] : tails
        return heads.flatMap { head in ends.map { head + $0 } }
    }

    /// A list; one of integer literals that starts as a JPEG or a PNG does is such a file.
    private func list(_ array: ArrayExprSyntax, _ scope: Scope) -> Value {
        var result = Value.combined(array.elements.map { evaluate($0.expression, scope) }, keepingPlain: true)
        result.isCollection = true
        let head = array.elements.prefix(3).map { element -> Int? in
            guard let number = element.expression.as(IntegerLiteralExprSyntax.self) else { return nil }
            let text = number.literal.text.lowercased()
            return text.hasPrefix("0x") ? Int(text.dropFirst(2), radix: 16) : Int(text)
        }
        if head == [255, 216, 255] { result.format.insert(.jpeg) }
        if head == [137, 80, 78] { result.format.insert(.other) }
        return result
    }

    private func operators(_ elements: [ExprSyntax], _ scope: Scope) -> Value {
        for (index, element) in elements.enumerated() where element.is(AssignmentExprSyntax.self) {
            let value = operators(Array(elements[(index + 1)...]), scope)
            assign(elements[..<index].first, value, scope)
            return Value()
        }
        if let index = elements.firstIndex(where: { $0.is(UnresolvedTernaryExprSyntax.self) }),
           let ternary = elements[index].as(UnresolvedTernaryExprSyntax.self) {
            let condition = elements[..<index].filter { !$0.is(BinaryOperatorExprSyntax.self) }.map { evaluate($0, scope) }
            var result = Value.combined([evaluate(ternary.thenExpression, scope),
                                         operators(Array(elements[(index + 1)...]), scope)], keepingPlain: true)
            // What pixels decide is a number about them, as a count of them is.
            if condition.contains(where: { !$0.pixels.isEmpty }) { result.flags.insert(.plain) }
            return result
        }
        var operands: [Value] = []
        var names: [String] = []
        for element in elements {
            if let binary = element.as(BinaryOperatorExprSyntax.self) {
                names.append(binary.operator.text)
            } else if element.is(UnresolvedAsExprSyntax.self) || element.is(UnresolvedIsExprSyntax.self)
                        || element.is(TypeExprSyntax.self) {
                continue
            } else {
                operands.append(evaluate(element, scope))
            }
        }
        if names.contains(where: { $0.hasSuffix("=") && !["==", "!=", "<=", ">=", "===", "!=="].contains($0) }) {
            // Moving a pointer writes nothing.
            if operands[0].isBuffer && (names.contains("+=") || names.contains("-=")) { return Value() }
            if operands.count > 1 {
                var value = Value.combined(Array(operands), keepingPlain: operands[0].isCollection)
                // An element added to, not a list appended to, is a sum or a count.
                if elements.first?.is(SubscriptCallExprSyntax.self) == true && !operands[1].isCollection { value.flags.insert(.plain) }
                assign(elements.first, value, scope)
            }
            return Value()
        }
        if names.contains(where: { ["==", "!=", "<", ">", "<=", ">=", "===", "!==", "&&", "||"].contains($0) }) {
            return .plain
        }
        if operands.count == 1 { return operands[0] }
        if names.contains("??") { return Value.combined(operands, keepingPlain: true) }
        // A pointer moved along is the same pointer, however far.
        if names.allSatisfy({ $0 == "+" || $0 == "-" }), let pointer = operands.first(where: { $0.isBuffer }) { return pointer }
        var result = Value.combined(operands, keepingPlain: operands.contains { $0.isCollection })
        if names.allSatisfy({ $0 == "+" }) && operands.contains(where: { !$0.strings.isEmpty }) {
            result.strings = operands.reduce([[]]) { Self.join($0, $1.resolved.strings) }
        }
        return result
    }

    /// The variable or other expression that an expression writes into or through.
    private static func root(of target: ExprSyntax) -> ExprSyntax {
        var expression = target
        while true {
            if let inner = expression.as(InOutExprSyntax.self) {
                expression = inner.expression
            } else if let inner = expression.as(SubscriptCallExprSyntax.self) {
                expression = inner.calledExpression
            } else if let inner = expression.as(MemberAccessExprSyntax.self), let base = inner.base {
                expression = base
            } else if let inner = expression.as(ForceUnwrapExprSyntax.self) {
                expression = inner.expression
            } else if let inner = expression.as(OptionalChainingExprSyntax.self) {
                expression = inner.expression
            } else {
                return expression
            }
        }
    }

    /// Puts `value` into what a cell holds. Numbers without a pixel written over pixels make them pixels
    /// of the probe's own.
    private static func put(_ value: Value, into cell: Cell) {
        var added = value
        if added.pixels.isEmpty && !cell.value.pixels.isEmpty { added.flags = .other }
        cell.value.merge(added)
    }

    /// The variable an expression is rooted at holds `cell` from now on.
    private func link(_ expression: ExprSyntax, _ cell: Cell, _ scope: Scope) {
        if let name = Self.root(of: expression).as(DeclReferenceExprSyntax.self), let owner = scope.owner(name.baseName.text) {
            owner.values[name.baseName.text]?.cells.append(cell)
        }
    }

    /// An assignment keeps what the variable held: which branch ran is not known.
    private func assign(_ target: ExprSyntax?, _ value: Value, _ scope: Scope) {
        guard let target else { return }
        let property = target.as(MemberAccessExprSyntax.self)?.declName.baseName.text
        let expression = Self.root(of: target)
        var added = value
        // A variable set again without a pixel holds a number of the probe's own, as a counter does.
        if added.pixels.isEmpty { added.flags.insert(.plain) }
        if let name = expression.as(DeclReferenceExprSyntax.self), let owner = scope.owner(name.baseName.text) {
            var held = owner.values[name.baseName.text]!
            // Setting a property of a context changes how it draws, not what it holds.
            if held.isContext, let property, property != "pointee" { return }
            if held.isView, let property {
                show(property, value, on: held)
                return
            }
            if !held.cells.isEmpty {
                if added.pixels.isEmpty && !held.pixels.isEmpty { added.flags = .other }
                for cell in held.cells { cell.value.merge(added) }
            }
            held.merge(added)
            held.isBuffer = owner.values[name.baseName.text]!.isBuffer
            owner.values[name.baseName.text] = held
        } else if let tuple = expression.as(TupleExprSyntax.self), tuple.elements.count > 1 {
            for element in tuple.elements { assign(element.expression, value, scope) }
        } else {
            // A pointer that no variable is: what is written goes to the memory it points into.
            for cell in evaluate(expression, scope).cells { Self.put(added, into: cell) }
        }
    }

    /// Properties of a view that place its picture and add none of their own.
    private static let placing: Set<String> = [
        "frame", "bounds", "center", "position", "anchorPoint", "origin", "size", "width", "height", "x", "y",
        "contentMode", "contentsGravity", "contentsScale", "contentScaleFactor", "magnificationFilter",
        "minificationFilter", "clipsToBounds", "masksToBounds", "isOpaque", "autoresizingMask",
        "translatesAutoresizingMaskIntoConstraints", "accessibilityIdentifier",
    ]

    /// Setting a property of a view: a picture it then shows, or something of the probe's own.
    private func show(_ property: String, _ value: Value, on view: Value) {
        if Self.placing.contains(property) { return }
        let held = value.resolved
        // `nil` and the clear color show nothing.
        if held.flags.isEmpty && held.format.isEmpty { return }
        let picture: Flags = property == "image" || property == "highlightedImage" || property == "contents" ? value.picture : .other
        draw(picture, into: view.cells)
    }

    /// The pixels of `source` copied into what `target` points at, whose value is `destination`.
    private func copy(_ source: Value, into target: ExprSyntax, _ destination: Value, _ scope: Scope) {
        var flags = source.resolved.flags.subtracting([.constant, .blank])
        if flags.isEmpty { flags = .plain }
        let written = Value(flags: flags)
        if Self.root(of: target).is(DeclReferenceExprSyntax.self) {
            assign(target, written, scope)
        } else {
            for cell in destination.cells { Self.put(written, into: cell) }
        }
    }

    /// Code not followed may have written anything into `value` and the variable that holds it.
    private func spoil(_ expression: ExprSyntax, _ value: Value, with written: [Value], _ scope: Scope) {
        var added = Value.combined(written, keepingPlain: true)
        added.flags.insert(.other)
        added.functions = []
        added.strings = []
        added.cells = []
        for cell in value.cells { cell.value.flags.insert(.other) }
        if let name = Self.root(of: expression).as(DeclReferenceExprSyntax.self), let owner = scope.owner(name.baseName.text) {
            for cell in owner.values[name.baseName.text]?.cells ?? [] { cell.value.flags.insert(.other) }
            owner.values[name.baseName.text]?.merge(added)
        }
    }

    /// The members through which pixels are reached; every other property is a number about them.
    private static let carriers: Set<String> = [
        "cgImage", "ciImage", "dataProvider", "data", "cgContext", "mutableBytes", "bytes", "baseAddress",
        "pointee", "first", "last", "images",
    ]

    private func member(_ access: MemberAccessExprSyntax, _ scope: Scope) -> Value {
        let name = access.declName.baseName.text
        guard let base = access.base else { return name == "clear" ? Value() : .plain }
        if name == "clear" && base.trimmedDescription == "UIColor" { return Value() }
        // A uniform type is its identifier, which names a file format.
        if base.as(DeclReferenceExprSyntax.self)?.baseName.text == "UTType" { return .text("public." + name) }
        var value = evaluate(base, scope)
        if Int(name) != nil || name == "self" || (name == "layer" && value.isView) || (name == "identifier" && !value.strings.isEmpty) { return value }
        if !Self.carriers.contains(name) { return .plain }
        value.isCollection = false
        if name == "pointee" { return Self.element(value) }
        if name == "mutableBytes" || name == "baseAddress" || (name == "data" && value.isContext) {
            value.isBuffer = true
            value.isContext = false
        }
        return value
    }

    // MARK: functions

    private func function(_ closure: ClosureExprSyntax, _ scope: Scope) -> Function {
        var names: [String] = []
        switch closure.signature?.parameterClause {
        case .simpleInput(let list): names = list.map { $0.name.text }
        case .parameterClause(let clause): names = clause.parameters.map { ($0.secondName ?? $0.firstName).text }
        case nil: break
        @unknown default: break
        }
        return Function(parameters: names.map { ($0, nil) }, body: closure.statements, scope: scope)
    }

    private func apply(_ function: Function, _ arguments: [Value]) -> Value {
        if running.filter({ $0 == function.body.id }).count > 1 || running.count > 24 {
            left = nil
            return Value.combined(arguments)
        }
        let scope = Scope(function.scope)
        var arguments = arguments
        // A closure after arguments fewer than the parameters is the last one: the others have defaults.
        if let last = arguments.last, !last.functions.isEmpty, arguments.count < function.parameters.count {
            arguments = Array(arguments.dropLast())
            scope.values[function.parameters.last!.name] = last
        }
        for (index, parameter) in function.parameters.enumerated() {
            if scope.values[parameter.name] != nil { continue }
            if index < arguments.count {
                scope.values[parameter.name] = arguments[index]
            } else if let fallback = parameter.fallback {
                scope.values[parameter.name] = evaluate(fallback, function.scope)
            } else {
                // `{ x, y in }` over pairs: the one argument is both.
                scope.values[parameter.name] = arguments.first ?? .plain
            }
        }
        for index in 0..<max(arguments.count, 3) {
            scope.values["$\(index)"] = index < arguments.count ? arguments[index] : arguments.first ?? .plain
        }
        running.append(function.body.id)
        let outer = returns
        returns = []
        let last = block(function.body, scope)
        var values = returns
        if function.body.count == 1 { values.append(last) }
        returns = outer
        running.removeLast()
        var result = Value()
        for value in values { result.merge(value) }
        left = function.parameters.map { scope.values[$0.name] ?? Value() }
        return result
    }

    /// A call of functions of the probe, whose `inout` parameters go back to the caller.
    private func callOwn(_ functions: [Function], _ expressions: [ExprSyntax], _ arguments: [Value], _ scope: Scope) -> Value {
        var result = Value()
        for function in functions {
            result.merge(apply(function, arguments))
            let parameters = left
            for (index, expression) in expressions.enumerated() where expression.is(InOutExprSyntax.self) {
                if let parameters, index < parameters.count {
                    assign(expression, parameters[index], scope)
                } else {
                    spoil(expression, arguments[index], with: arguments, scope)
                }
            }
        }
        return result
    }

    // MARK: calls

    private func invocation(_ call: FunctionCallExprSyntax, _ scope: Scope) -> Value {
        var labels: [String] = []
        var arguments: [Value] = []
        var expressions: [ExprSyntax] = []
        for argument in call.arguments {
            labels.append(argument.label?.text ?? "")
            expressions.append(argument.expression)
            arguments.append(evaluate(argument.expression, scope))
        }
        var closures: [ExprSyntax] = []
        if let closure = call.trailingClosure { closures.append(ExprSyntax(closure)) }
        closures += call.additionalTrailingClosures.map { ExprSyntax($0.closure) }
        for closure in closures {
            labels.append("")
            expressions.append(closure)
            arguments.append(evaluate(closure, scope))
        }
        var callee = call.calledExpression
        while let generic = callee.as(GenericSpecializationExprSyntax.self) { callee = generic.expression }
        // `[UInt8](…)` and `[String: Any]()` name a type, which holds no number.
        if callee.is(ArrayExprSyntax.self) { return global("Array", labels, expressions, arguments, scope) }
        if callee.is(DictionaryExprSyntax.self) { return global("Dictionary", labels, expressions, arguments, scope) }
        if let access = callee.as(MemberAccessExprSyntax.self) {
            let name = access.declName.baseName.text
            if name == "init", let base = access.base {
                var type = base
                while let generic = type.as(GenericSpecializationExprSyntax.self) { type = generic.expression }
                let typeName = type.is(ArrayExprSyntax.self) ? "Array" : type.is(DictionaryExprSyntax.self) ? "Dictionary" : type.trimmedDescription
                return global(typeName, labels, expressions, arguments, scope)
            }
            guard let base = access.base else { return Value.combined(arguments) }
            return method(name, base, labels, expressions, arguments, scope)
        }
        if let name = callee.as(DeclReferenceExprSyntax.self) {
            let text = name.baseName.text
            if let held = scope[text], !held.functions.isEmpty { return callOwn(held.functions, expressions, arguments, scope) }
            return global(text, labels, expressions, arguments, scope)
        }
        let value = evaluate(callee, scope)
        if !value.functions.isEmpty { return callOwn(value.functions, expressions, arguments, scope) }
        for (expression, argument) in zip(expressions, arguments) where expression.is(InOutExprSyntax.self) {
            spoil(expression, argument, with: arguments, scope)
        }
        return invoke([value] + arguments)
    }

    /// A call of code not known: its closures run over what it was given, and so is its result.
    private func invoke(_ arguments: [Value]) -> Value {
        var given = Value.combined(arguments.filter { $0.functions.isEmpty })
        given.isContext = false
        var values = [given]
        for argument in arguments {
            for function in argument.functions {
                values.append(apply(function, Array(repeating: given, count: max(function.parameters.count, 1))))
            }
        }
        var result = Value.combined(values)
        result.functions = []
        return result
    }

    private func formats(_ type: Value) -> Format {
        let strings = type.resolved.strings
        if strings.isEmpty { return [.jpeg, .other] }
        var result: Format = []
        for string in strings {
            if string == ["public.jpeg"] {
                result.insert(.jpeg)
            } else if string.contains(nil) {
                result.formUnion([.jpeg, .other])
            } else {
                result.insert(.other)
            }
        }
        return result
    }

    private func write(_ destination: Value, _ picture: Flags) {
        for target in destination.resolved.targets {
            target.cell.value.format.formUnion(target.format)
            target.cell.value.content.formUnion(picture)
        }
    }

    private func context(_ cells: [Cell]) -> Value {
        var value = Value()
        value.cells = cells
        value.isContext = true
        return value
    }

    /// Runs `actions` with a context of its own, as a renderer does.
    private func render(_ actions: [Value]) -> Cell {
        let cell = Cell()
        current.append(cell)
        for action in actions {
            for function in action.functions { _ = apply(function, [context([cell])]) }
        }
        current.removeLast()
        return cell
    }

    private func draw(_ flags: Flags, into cells: [Cell]) {
        for cell in cells { cell.value.flags.formUnion(flags) }
    }

    private func global(_ name: String, _ labels: [String], _ expressions: [ExprSyntax], _ arguments: [Value],
                        _ scope: Scope) -> Value {
        // How much of a buffer is taken says nothing about what it holds.
        let taken = labels.indices.filter { !["count", "capacity", "length"].contains(labels[$0]) }
        let labels = taken.map { labels[$0] }
        let expressions = taken.map { expressions[$0] }
        let arguments = taken.map { arguments[$0] }
        let first = arguments.first ?? .plain
        let label = labels.first ?? ""
        // A buffer made of one number is there to be filled.
        if label == "repeating", expressions[0].is(IntegerLiteralExprSyntax.self) || expressions[0].is(FloatLiteralExprSyntax.self),
           ["Array", "ContiguousArray", "Data"].contains(name) {
            var result = Value(flags: .blank)
            result.isCollection = true
            return result
        }
        switch name {
        case "Array", "ContiguousArray", "Dictionary":
            var result = Value.combined(arguments)
            result.isCollection = true
            return result
        case "UIView", "UIImageView", "CALayer":
            let cell = Cell()
            var view = Value(cells: [cell])
            view.isView = true
            // A copy of another layer shows what is not followed.
            for (index, label) in labels.enumerated() where label != "frame" {
                show(label, arguments[index], on: view)
            }
            return view
        case "CFDataCreateMutable", "CFDataCreateMutableCopy":
            let cell = Cell()
            if name == "CFDataCreateMutableCopy" && arguments.count > 2 { cell.value = arguments[2].resolved }
            return Value(cells: [cell])
        case "memcpy", "memmove":
            if arguments.count > 1 { copy(arguments[1], into: expressions[0], arguments[0], scope) }
            return .plain
        case "CFDataGetBytes":
            if arguments.count > 2 { copy(first, into: expressions[2], arguments[2], scope) }
            return .plain
        case "Data", "NSData", "NSMutableData":
            if label == "base64Encoded" {
                let strings = first.resolved.strings
                let jpeg = !strings.isEmpty && strings.allSatisfy { $0.first??.hasPrefix("/9j/") == true }
                return .file(jpeg ? .jpeg : .other, content: [])
            }
            if label == "contentsOf" || label == "contentsOfFile" { return Value(cells: [files]) }
            if name == "NSMutableData" {
                let cell = Cell()
                if !arguments.isEmpty { cell.value = first.resolved }
                return Value(cells: [cell])
            }
            return Value.combined(arguments)
        case "String": return arguments.count == 1 && !first.resolved.strings.isEmpty ? first : Value.unknownText
        case "CGDataProvider":
            if label == "url" || label == "filename" { return Value(cells: [files]) }
            return Value.combined(arguments)
        case "CGImage":
            if label.hasSuffix("DataProviderSource") { return .pixelData(first.decoded) }
            if let index = labels.firstIndex(of: "provider") {
                let pixels = arguments[index].pixels
                return .pixelData(pixels.isEmpty ? .other : pixels)
            }
            return Value.combined(arguments)
        case "CGContext":
            // The context draws into the memory it is given, which the one that holds it sees.
            var cells: [Cell] = []
            if let index = labels.firstIndex(of: "data"), !expressions[index].is(NilLiteralExprSyntax.self) {
                cells = arguments[index].cells
                if cells.isEmpty {
                    cells = [Cell()]
                    link(expressions[index], cells[0], scope)
                }
                for cell in cells { cell.value.flags.formUnion(arguments[index].pixels) }
            }
            return context(cells.isEmpty ? [Cell()] : cells)
        case "UIImage":
            switch label {
            case "data": return .pixelData(first.decoded)
            case "cgImage", "ciImage": return .pixelData(first.picture)
            case "contentsOfFile": return .pixelData(Value(cells: [files]).decoded)
            case "named", "systemName": return .pixelData(.other)
            default: return Value.combined(arguments)
            }
        case "CGImageSourceCreateWithData", "CGImageSourceCreateWithDataProvider":
            let cell = Cell()
            cell.value = first
            return Value(cells: [cell])
        case "CGImageSourceCreateWithURL":
            return Value(cells: [files])
        case "CGImageSourceCreateIncremental":
            return Value(cells: [Cell()])
        case "CGImageSourceUpdateData", "CGImageSourceUpdateDataProvider":
            if arguments.count > 1 { first.cells.forEach { $0.value.merge(arguments[1]) } }
            return .plain
        case "CGImageSourceCreateImageAtIndex", "CGImageSourceCreateThumbnailAtIndex":
            return .pixelData(first.decoded)
        case "CGImageSourceGetType":
            let format = first.resolved.format
            var result = Value.plain
            if format.contains(.jpeg) { result.strings.append(["public.jpeg"]) }
            if format.contains(.other) { result.strings.append(["public.png"]) }
            return result
        case "CGImageDestinationCreateWithData", "CGImageDestinationCreateWithDataConsumer":
            var result = Value()
            let format = formats(arguments.count > 1 ? arguments[1] : .plain)
            result.targets = first.cells.map { ($0, format) }
            return result
        case "CGImageDestinationCreateWithURL":
            var result = Value()
            result.targets = [(files, formats(arguments.count > 1 ? arguments[1] : .plain))]
            return result
        case "CGImageDestinationAddImage":
            if arguments.count > 1 { write(first, arguments[1].picture) }
            return .plain
        case "CGImageDestinationAddImageFromSource":
            if arguments.count > 1 { write(first, arguments[1].decoded) }
            return .plain
        case "UIGraphicsImageRenderer", "UIGraphicsImageRendererFormat":
            return .plain
        case "UIGraphicsBeginImageContext", "UIGraphicsBeginImageContextWithOptions":
            current.append(Cell())
            return .plain
        case "UIGraphicsEndImageContext":
            if !current.isEmpty { current.removeLast() }
            return .plain
        case "UIGraphicsGetCurrentContext":
            return current.last.map { context([$0]) } ?? .plain
        case "UIGraphicsGetImageFromCurrentImageContext":
            return current.last.map { Value(cells: [$0]) } ?? .pixelData(.other)
        case "withExtendedLifetime":
            for function in arguments.dropFirst().flatMap(\.functions) { _ = apply(function, [first]) }
            return .plain
        case "UIRectFill", "UIRectFrame", "UIRectFillUsingBlendMode":
            draw(.other, into: current)
            return .plain
        case "UIImageWriteToSavedPhotosAlbum", "CFDataGetLength", "CGImageSourceGetCount", "CGImageSourceGetStatus",
             "CGImageSourceGetStatusAtIndex", "CGImageSourceCopyProperties", "CGImageSourceCopyPropertiesAtIndex",
             "CGImageDestinationFinalize", "CGImageDestinationSetProperties", "CGColor", "CGColorSpace", "stride":
            return .plain
        case "CFDataGetBytePtr":
            var result = first
            result.isBuffer = true
            return result
        default:
            for argument in arguments where argument.isContext { draw(.other, into: argument.cells) }
            if !Self.readers.contains(name) {
                for (expression, argument) in zip(expressions, arguments)
                where expression.is(InOutExprSyntax.self) || argument.isBuffer || !argument.cells.isEmpty {
                    spoil(expression, argument, with: arguments, scope)
                }
            }
            var result = invoke(arguments)
            if name.hasPrefix("UnsafeMutable") || name.hasPrefix("UnsafeBufferPointer") { result.isBuffer = true }
            return result
        }
    }

    /// Calls that write into nothing they are given.
    private static let readers: Set<String> = [
        "Array", "Double", "Float", "CGFloat", "Int", "Int32", "Int64", "UInt", "UInt8", "UInt16", "UInt32",
        "UnsafeBufferPointer", "UnsafeRawBufferPointer", "max", "min", "abs", "zip", "print",
    ]

    /// Members of a context that put no picture into it.
    private static let settings: Set<String> = [
        "saveGState", "restoreGState", "translateBy", "scaleBy", "rotate", "concatenate", "clip", "beginPath",
        "addRect", "addEllipse", "addPath", "move", "addLine", "addArc", "addCurve", "addQuadCurve", "closePath",
        "beginTransparencyLayer", "endTransparencyLayer", "flush", "synchronize", "clear",
    ]

    private func method(_ name: String, _ base: ExprSyntax, _ labels: [String], _ expressions: [ExprSyntax],
                        _ arguments: [Value], _ scope: Scope) -> Value {
        let receiver = evaluate(base, scope)
        let first = arguments.first ?? .plain
        if name == "record" && arguments.count > 1 && labels[0].isEmpty {
            record(first, arguments[1])
            return Value()
        }
        if name == "samples" && labels == ["", "", "size", "points"] {
            // What a view shows is what its points are read from; anything but a view is not followed.
            let view = arguments[1]
            record(first, view.isView && !view.pixels.isEmpty ? .pixelData(view.pixels) : .pixelData(.other))
            return Value()
        }
        if receiver.isView {
            switch name {
            case "addSubview", "addSublayer", "insertSubview", "insertSublayer":
                if first.isView {
                    for cell in receiver.cells {
                        cell.value.cells += first.cells.filter { added in added !== cell }
                    }
                } else {
                    draw(.other, into: receiver.cells)
                }
                return .plain
            case "layoutIfNeeded", "setNeedsLayout", "setNeedsDisplay", "sizeToFit", "removeFromSuperview",
                 "removeFromSuperlayer", "bringSubviewToFront", "sendSubviewToBack":
                return .plain
            default: break
            }
        }
        switch name {
        case "append", "insert", "updateValue", "formUnion":
            var added = Value.combined(arguments, keepingPlain: true)
            added.isCollection = true
            assign(base, added, scope)
            return .plain
        case "write":
            if labels.first == "to" { files.value.merge(receiver.resolved) }
            return .plain
        case "jpegData", "pngData":
            let format: Format = name == "jpegData" ? .jpeg : .other
            if labels.contains("actions") || arguments.contains(where: { !$0.functions.isEmpty }) {
                return .file(format, content: render(arguments).value.flags.intersection(.pixels))
            }
            return .file(format, content: receiver.picture)
        case "image" where arguments.contains(where: { !$0.functions.isEmpty }) && !receiver.isContext:
            return Value(cells: [render(arguments)])
        case "makeImage" where receiver.isContext:
            let flags = receiver.pixels
            return .pixelData(flags.isEmpty ? .other : flags)
        case "draw", "drawAsPattern":
            if receiver.isContext {
                draw(labels.first == "" ? first.picture : .other, into: receiver.cells)
            } else {
                draw(receiver.picture, into: current)
            }
            return .plain
        default: break
        }
        if receiver.isContext {
            if Self.settings.contains(name) || name.hasPrefix("set") { return .plain }
            if name != "assumingMemoryBound" && name != "bindMemory" { draw(.other, into: receiver.cells) }
        }
        for argument in arguments where argument.isContext { draw(.other, into: argument.cells) }
        // A path, a view or a text that paints itself goes into the current context.
        if !receiver.isContext && ["draw", "fill", "stroke", "render"].contains(where: name.hasPrefix) {
            draw(.other, into: current)
        }
        switch name {
        case "allocate":
            var result = Value(cells: [Cell()])
            result.isBuffer = true
            return result
        case "reserveCapacity", "deallocate", "removeAll":
            return .plain
        case "copyBytes", "copyMemory", "initialize", "update", "moveInitialize" where !receiver.isContext:
            if let index = labels.firstIndex(of: "to") {
                copy(receiver, into: expressions[index], arguments[index], scope)
                return .plain
            }
            if let index = labels.firstIndex(of: "from") {
                copy(arguments[index], into: base, receiver, scope)
                return .plain
            }
            // Filling a buffer before it is filled with pixels leaves it as it was.
            if labels.first == "repeating" && first.pixels.isEmpty { return .plain }
            spoil(base, receiver, with: [receiver] + arguments, scope)
            return .plain
        case "replaceSubrange" where labels.contains("with"):
            var added = Value.combined([arguments[labels.firstIndex(of: "with")!]], keepingPlain: true)
            added.isCollection = true
            assign(base, added, scope)
            return .plain
        case "map", "compactMap", "flatMap", "forEach", "withUnsafeBytes", "withUnsafeMutableBytes",
             "withUnsafeBufferPointer", "withUnsafeMutableBufferPointer":
            var element = receiver
            element.isCollection = false
            if name.hasPrefix("withUnsafe") {
                // The closure writes through the pointer into the variable it was taken from.
                if name.hasPrefix("withUnsafeMutable") {
                    let cell = Cell()
                    cell.value.flags = receiver.pixels
                    link(base, cell, scope)
                    element.cells.append(cell)
                }
                element.isBuffer = true
            } else {
                element = Self.element(element)
            }
            var result = Value()
            for function in first.functions {
                result.merge(apply(function, Array(repeating: element, count: max(function.parameters.count, 1))))
            }
            if first.functions.isEmpty { result = invoke([receiver] + arguments) }
            if name.hasSuffix("ap") || name.hasSuffix("Map") { result.isCollection = true }
            return result
        case "assumingMemoryBound", "bindMemory", "load", "loadUnaligned", "filter", "prefix", "suffix", "dropFirst", "dropLast", "joined", "sorted",
             "reversed", "enumerated", "subdata", "advanced", "copy", "cropping", "withRenderingMode",
             "withHorizontallyFlippedOrientation", "resizableImage", "preparingForDisplay", "preparingThumbnail",
             "imageFlippedForRightToLeftLayoutDirection", "withAlignmentRectInsets", "withConfiguration",
             "byPreparingForDisplay", "byPreparingThumbnail":
            var result = receiver
            for function in arguments.flatMap(\.functions) { _ = apply(function, [receiver]) }
            if name == "assumingMemoryBound" || name == "bindMemory" || name == "advanced" { result.isBuffer = true }
            if name == "load" || name == "loadUnaligned" { result = Self.element(result) }
            result.isContext = false
            return result
        case "reduce":
            // A sum, a count or a choice among pixels: a number about them.
            var result = invoke([receiver] + arguments)
            result.flags.insert(.plain)
            return result
        case "contains", "elementsEqual", "isEqual", "starts", "count", "firstIndex", "lastIndex":
            _ = invoke([receiver] + arguments)
            return .plain
        case "withTintColor":
            var result = receiver
            result.flags.insert(.other)
            return result
        default:
            // A method not known may change what it is called on and the buffers it is given.
            if !receiver.isContext { spoil(base, receiver, with: [receiver] + arguments, scope) }
            for (expression, argument) in zip(expressions, arguments)
            where expression.is(InOutExprSyntax.self) || argument.isBuffer || !argument.cells.isEmpty {
                spoil(expression, argument, with: [receiver] + arguments, scope)
            }
            return invoke([receiver] + arguments)
        }
    }

    private func record(_ key: Value, _ value: Value) {
        let strings = key.resolved.strings
        let flags = value.resolved.flags
        for string in strings.isEmpty ? [[nil]] : strings {
            if let index = records.firstIndex(where: { $0.key == string }) {
                records[index].flags.formUnion(flags)
            } else {
                records.append(Record(key: string, flags: flags))
            }
        }
    }
}

extension Value {
    /// A string that is not known.
    static var unknownText: Value {
        var value = Value.plain
        value.strings = [[nil]]
        return value
    }
}
