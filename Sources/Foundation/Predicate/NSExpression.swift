// SPDX-License-Identifier: Apache-2.0
// Expression storage and evaluation. See docs/spec/Foundation/NSPredicate.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

internal enum ExpressionBody {
    case abstract(NSExpression.ExpressionType)
    case constant(Any?)
    case evaluatedObject
    case variable(String)
    case path(NSExpression?, String)
    case function(String, NSExpression?, [NSExpression])
    case aggregate([NSExpression])
    case set(NSExpression.ExpressionType, NSExpression, NSExpression)
    case subquery(NSExpression, String, NSPredicate)
    case conditional(NSPredicate, NSExpression, NSExpression)
    case block((Any?, [NSExpression], NSMutableDictionary?) -> Any, [NSExpression])
    case index(NSExpression, NSExpression?, String)
    case assignment(String, NSExpression)
}

@objc(NSExpression)
open class NSExpression: NSObject, NSCopying, NSSecureCoding {
    internal let body: ExpressionBody
    private var evaluationAllowed = true

    internal init(body: ExpressionBody) {
        self.body = body
        super.init()
    }

    public init(expressionType type: ExpressionType) {
        body = .abstract(type)
        super.init()
    }

    public convenience init(format expressionFormat: String, argumentArray arguments: [Any]) {
        self.init(body: PredicateParser(expressionFormat, arguments).parseExpression().body)
    }

    public convenience init(format expressionFormat: String, arguments argList: CVaListPointer) {
        self.init(body: PredicateParser(expressionFormat, argList).parseExpression().body)
    }

    public convenience init(format expressionFormat: String, _ args: any CVarArg...) {
        self.init(format: expressionFormat, argumentArray: args)
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard let type = ExpressionType(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NS.type"))) else { return nil }
        switch type {
        case .constantValue:
            let classes: [AnyClass] = [NSString.self, NSNumber.self, NSNull.self, NSDate.self,
                                       NSArray.self, NSDictionary.self, NSSet.self, NSData.self]
            body = .constant(coder.containsValue(forKey: "NS.constant")
                ? coder.decodeObject(of: classes, forKey: "NS.constant") : nil)
        case .evaluatedObject: body = .evaluatedObject
        case .variable, .keyPath:
            guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.name") as String? else { return nil }
            if type == .variable {
                body = .variable(name)
            } else {
                let base = coder.containsValue(forKey: "NS.base") ? coder.decodeObject(of: NSExpression.self, forKey: "NS.base") : nil
                body = .path(base, name)
            }
        case .aggregate, .function:
            guard let arguments = coder.decodeObject(of: [NSArray.self, NSExpression.self], forKey: "NS.arguments") as? [NSExpression]
            else { return nil }
            if type == .aggregate {
                body = .aggregate(arguments)
            } else {
                guard let name = coder.decodeObject(of: NSString.self, forKey: "NS.name") as String? else { return nil }
                let base = coder.containsValue(forKey: "NS.base") ? coder.decodeObject(of: NSExpression.self, forKey: "NS.base") : nil
                guard base != nil || predicateFunctions[name] == arguments.count else { return nil }
                body = .function(name, base, arguments)
            }
        case .unionSet, .intersectSet, .minusSet:
            guard let left = coder.decodeObject(of: NSExpression.self, forKey: "NS.left"),
                  let right = coder.decodeObject(of: NSExpression.self, forKey: "NS.right") else { return nil }
            body = .set(type, left, right)
        case .subquery:
            guard let source = coder.decodeObject(of: NSExpression.self, forKey: "NS.base"),
                  let variable = coder.decodeObject(of: NSString.self, forKey: "NS.name") as String?,
                  let predicate = coder.decodeObject(of: NSPredicate.self, forKey: "NS.predicate") else { return nil }
            body = .subquery(source, variable, predicate)
        case .conditional:
            guard let predicate = coder.decodeObject(of: NSPredicate.self, forKey: "NS.predicate"),
                  let yes = coder.decodeObject(of: NSExpression.self, forKey: "NS.left"),
                  let no = coder.decodeObject(of: NSExpression.self, forKey: "NS.right") else { return nil }
            body = .conditional(predicate, yes, no)
        case .anyKey: body = .abstract(.anyKey)
        default: return nil
        }
        evaluationAllowed = !coder.requiresSecureCoding
        super.init()
    }

    public convenience init(forConstantValue obj: Any?) { self.init(body: .constant(obj)) }

    open class func expressionForEvaluatedObject() -> NSExpression {
        NSExpression(body: .evaluatedObject)
    }

    public convenience init(forKeyPath keyPath: String) { self.init(body: .path(nil, keyPath)) }

    public convenience init<Root, Value>(forKeyPath keyPath: KeyPath<Root, Value>) {
        guard let name = keyPath._kvcKeyPathString else { preconditionFailure("Expected a KVC key path") }
        self.init(forKeyPath: name)
    }

    public convenience init(forVariable string: String) { self.init(body: .variable(string)) }

    open class func expressionForAnyKey() -> NSExpression { NSExpression(expressionType: .anyKey) }

    public convenience init(forAggregate subexpressions: [NSExpression]) { self.init(body: .aggregate(subexpressions)) }

    public convenience init(forUnionSet left: NSExpression, with right: NSExpression) {
        self.init(body: .set(.unionSet, left, right))
    }

    public convenience init(forIntersectSet left: NSExpression, with right: NSExpression) {
        self.init(body: .set(.intersectSet, left, right))
    }

    public convenience init(forMinusSet left: NSExpression, with right: NSExpression) {
        self.init(body: .set(.minusSet, left, right))
    }

    public convenience init(forSubquery expression: NSExpression, usingIteratorVariable variable: String, predicate: NSPredicate) {
        self.init(body: .subquery(expression, variable, predicate))
    }

    public convenience init(forConditional predicate: NSPredicate, trueExpression: NSExpression, falseExpression: NSExpression) {
        self.init(body: .conditional(predicate, trueExpression, falseExpression))
    }

    public convenience init(block: @escaping (Any?, [NSExpression], NSMutableDictionary?) -> Any, arguments: [NSExpression]?) {
        self.init(body: .block(block, arguments ?? []))
    }

    public convenience init(forFunction name: String, arguments parameters: [Any]) {
        let name = name == "random:" ? "randomn:" : name
        precondition(predicateFunctions[name] != nil, "Unknown expression function")
        self.init(body: .function(name, nil, parameters.map { $0 as? NSExpression ?? NSExpression(forConstantValue: $0) }))
    }

    public convenience init(forFunction target: NSExpression, selectorName name: String, arguments parameters: [Any]?) {
        self.init(body: .function(name, target, (parameters ?? []).map { $0 as? NSExpression ?? NSExpression(forConstantValue: $0) }))
    }

    open var expressionType: ExpressionType {
        switch body {
        case let .abstract(type), let .set(type, _, _): type
        case .constant: .constantValue
        case .evaluatedObject: .evaluatedObject
        case .variable: .variable
        case .path: .keyPath
        case .function, .index, .assignment: .function
        case .aggregate: .aggregate
        case .subquery: .subquery
        case .conditional: .conditional
        case .block: .block
        }
    }

    open var constantValue: Any? {
        guard case let .constant(value) = body else { preconditionFailure("Expected a constant expression") }
        return value
    }

    open var keyPath: String {
        guard case let .path(_, name) = body else { preconditionFailure("Expected a key path expression") }
        return name
    }

    open var function: String {
        guard case let .function(name, _, _) = body else { preconditionFailure("Expected a function expression") }
        return name
    }

    open var variable: String {
        switch body {
        case let .variable(name), let .subquery(_, name, _): return name
        default: preconditionFailure("Expected a variable or subquery expression")
        }
    }

    open var operand: NSExpression {
        switch body {
        case let .function(_, target, _): return target ?? .expressionForEvaluatedObject()
        case let .path(target, _): return target ?? .expressionForEvaluatedObject()
        default: preconditionFailure("Expected an expression with an operand")
        }
    }

    open var arguments: [NSExpression]? {
        switch body {
        case let .function(_, _, args), let .block(_, args): return args
        default: preconditionFailure("Expected an expression with arguments")
        }
    }

    open var collection: Any {
        switch body {
        case let .aggregate(elements): return elements
        case let .subquery(source, _, _): return source
        default: preconditionFailure("Expected a collection expression")
        }
    }

    open var predicate: NSPredicate {
        switch body {
        case let .subquery(_, _, predicate), let .conditional(predicate, _, _): return predicate
        default: preconditionFailure("Expected an expression with a predicate")
        }
    }

    open var left: NSExpression {
        guard case let .set(_, left, _) = body else { preconditionFailure("Expected a set expression") }
        return left
    }

    open var right: NSExpression {
        guard case let .set(_, _, right) = body else { preconditionFailure("Expected a set expression") }
        return right
    }

    open var `true`: NSExpression {
        guard case let .conditional(_, yes, _) = body else { preconditionFailure("Expected a conditional expression") }
        return yes
    }

    open var `false`: NSExpression {
        guard case let .conditional(_, _, no) = body else { preconditionFailure("Expected a conditional expression") }
        return no
    }

    open var expressionBlock: (Any?, [NSExpression], NSMutableDictionary?) -> Any {
        guard case let .block(block, _) = body else { preconditionFailure("Expected a block expression") }
        return block
    }

    open func expressionValue(with object: Any?, context: NSMutableDictionary?) -> Any? {
        precondition(evaluationAllowed, "Decoded expression requires allowEvaluation()")
        func evaluate(_ expression: NSExpression) -> Any? {
            expression.expressionValue(with: object, context: context)
        }
        switch body {
        case let .constant(value): return value
        case .evaluatedObject: return object
        case let .variable(name):
            guard let value = context?[name] else { preconditionFailure("Unbound expression variable \(name)") }
            return value
        case let .path(base, name):
            return predicateKeyPath(base.map(evaluate) ?? object, name)
        case let .aggregate(elements): return elements.map { evaluate($0) ?? NSNull() }
        case let .function(name, target, arguments):
            let values = arguments.map(evaluate)
            if let target { return predicateInvoke(evaluate(target), name, values) }
            return evaluatePredicateFunction(name, values)
        case let .set(type, left, right):
            guard let lhs = evaluate(left) as? NSSet, let rhs = predicateElements(evaluate(right)) else {
                preconditionFailure("Invalid set expression operands")
            }
            let result = NSMutableSet(array: lhs.allObjects)
            let other = NSSet(array: rhs)
            switch type {
            case .unionSet: for item in rhs { result.add(item) }
            case .intersectSet: for item in lhs.allObjects where !other.contains(item) { result.remove(item) }
            case .minusSet: for item in rhs { result.remove(item) }
            default: preconditionFailure("Invalid set expression type")
            }
            return NSSet(set: result)
        case let .subquery(source, name, predicate):
            guard let elements = predicateElements(evaluate(source)) else {
                preconditionFailure("SUBQUERY requires a collection")
            }
            var bindings = predicateBindings(context)
            return elements.filter {
                bindings[name] = $0
                return predicate.evaluate(with: object, substitutionVariables: bindings)
            }
        case let .conditional(predicate, yes, no):
            return evaluate(predicate.evaluate(with: object, substitutionVariables: context.map { predicateBindings($0) }) ? yes : no)
        case let .block(block, args): return block(object, args, context)
        case let .index(source, index, special):
            let value = evaluate(source)
            if let index, let dictionary = value as? NSDictionary, let key = evaluate(index) {
                return dictionary.object(forKey: key)
            }
            guard let elements = predicateElements(value, dictionary: false) else {
                preconditionFailure("Indexed expression requires a collection")
            }
            switch special {
            case "FIRST": return elements.first
            case "LAST": return elements.last
            case "SIZE": return elements.count
            default:
                guard let index, let number = evaluate(index) as? NSNumber else {
                    nashiUnimplemented("NSExpression.expressionValue(with:context:)")
                }
                let offset = Int(number.int64Value)
                precondition(elements.indices.contains(offset), "Expression array index out of range")
                return elements[offset]
            }
        case let .assignment(name, expression):
            let value = evaluate(expression)
            context?[name] = value
            return value
        case .abstract:
            preconditionFailure("Expression has no in-memory evaluation")
        }
    }

    internal func binding(_ variables: [String: Any]) -> NSExpression {
        let result: ExpressionBody
        switch body {
        case let .variable(name):
            guard let value = variables[name] else { return self }
            result = .constant(value is NSNull ? nil : value)
        case let .path(base, name): result = .path(base?.binding(variables), name)
        case let .aggregate(elements): result = .aggregate(elements.map { $0.binding(variables) })
        case let .function(name, base, args): result = .function(name, base?.binding(variables), args.map { $0.binding(variables) })
        case let .set(type, left, right): result = .set(type, left.binding(variables), right.binding(variables))
        case let .conditional(predicate, yes, no):
            result = .conditional(predicate.withSubstitutionVariables(variables), yes.binding(variables), no.binding(variables))
        case let .subquery(source, name, predicate):
            var outer = variables
            outer.removeValue(forKey: name)
            result = .subquery(source.binding(variables), name, predicate.withSubstitutionVariables(outer))
        case let .index(source, index, special): result = .index(source.binding(variables), index?.binding(variables), special)
        case let .assignment(name, value): result = .assignment(name, value.binding(variables))
        case let .block(block, args): result = .block(block, args.map { $0.binding(variables) })
        default: return self
        }
        let expression = NSExpression(body: result)
        expression.evaluationAllowed = evaluationAllowed
        return expression
    }

    open override var description: String { rendered() }
    open override var debugDescription: String { description }

    internal func rendered(minimumPrecedence: Int = 0) -> String {
        switch body {
        case let .constant(value): return predicateConstantFormat(value)
        case .evaluatedObject: return "SELF"
        case let .variable(name): return "$" + name
        case let .path(base, name): return base.map { $0.rendered(minimumPrecedence: 5) + "." + name } ?? name
        case let .aggregate(values): return "{" + values.map(\.description).joined(separator: ", ") + "}"
        case let .function(name, target, args):
            if let target {
                return "FUNCTION(" + ([target.description, predicateConstantFormat(name)] + args.map(\.description)).joined(separator: ", ") + ")"
            }
            if name == "cast:to:" {
                return "CAST(" + args.map(\.description).joined(separator: ", ") + ")"
            }
            if let (symbol, precedence) = predicateArithmetic[name], args.count == 2 {
                let rightBinding = precedence + (symbol == "**" ? 0 : 1)
                let text = args[0].rendered(minimumPrecedence: precedence)
                    + " " + symbol + " " + args[1].rendered(minimumPrecedence: rightBinding)
                return precedence < minimumPrecedence ? "(\(text))" : text
            }
            return name + "(" + args.map(\.description).joined(separator: ", ") + ")"
        case let .index(source, index, special): return "\(source.rendered(minimumPrecedence: 5))[\(index?.description ?? special)]"
        case let .assignment(name, value): return "$\(name) := \(value)"
        case let .subquery(source, name, predicate): return "SUBQUERY(\(source), $\(name), \(predicate))"
        case let .conditional(predicate, yes, no): return "TERNARY(\(predicate), \(yes), \(no))"
        case let .set(type, left, right):
            let name = type == .unionSet ? "UNION" : type == .intersectSet ? "INTERSECT" : "MINUS"
            return "\(name)(\(left), \(right))"
        case .block: return "BLOCK"
        case .abstract(.anyKey): return "ANYKEY"
        case .abstract: return super.description
        }
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSExpression else { return false }
        if self === other { return true }
        if case .block = body { return false }
        if case .block = other.body { return false }
        return expressionType == other.expressionType && description == other.description
    }

    open override var hash: Int {
        if case .block = body { return ObjectIdentifier(self).hashValue }
        return description.hashValue
    }

    open func allowEvaluation() {
        evaluationAllowed = true
        switch body {
        case let .path(base, _): base?.allowEvaluation()
        case let .function(_, base, args):
            base?.allowEvaluation()
            args.forEach { $0.allowEvaluation() }
        case let .aggregate(args), let .block(_, args): args.forEach { $0.allowEvaluation() }
        case let .set(_, left, right):
            left.allowEvaluation()
            right.allowEvaluation()
        case let .subquery(source, _, predicate):
            source.allowEvaluation()
            predicate.allowEvaluation()
        case let .conditional(predicate, yes, no):
            predicate.allowEvaluation()
            yes.allowEvaluation()
            no.allowEvaluation()
        case let .index(source, index, _):
            source.allowEvaluation()
            index?.allowEvaluation()
        case let .assignment(_, expression): expression.allowEvaluation()
        default: break
        }
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        let result = NSExpression(body: body)
        result.evaluationAllowed = evaluationAllowed
        return result
    }

    open func encode(with coder: NSCoder) {
        coder.encode(Int(bitPattern: expressionType.rawValue), forKey: "NS.type")
        switch body {
        case let .constant(value):
            if let value { coder.encode(value, forKey: "NS.constant") }
        case let .variable(name): coder.encode(name, forKey: "NS.name")
        case let .path(base, name):
            coder.encode(name, forKey: "NS.name")
            if let base { coder.encode(base, forKey: "NS.base") }
        case let .function(name, base, arguments):
            coder.encode(name, forKey: "NS.name")
            coder.encode(arguments, forKey: "NS.arguments")
            if let base { coder.encode(base, forKey: "NS.base") }
        case let .aggregate(arguments): coder.encode(arguments, forKey: "NS.arguments")
        case let .set(_, left, right):
            coder.encode(left, forKey: "NS.left")
            coder.encode(right, forKey: "NS.right")
        case let .subquery(source, name, predicate):
            coder.encode(source, forKey: "NS.base")
            coder.encode(name, forKey: "NS.name")
            coder.encode(predicate, forKey: "NS.predicate")
        case let .conditional(predicate, yes, no):
            coder.encode(predicate, forKey: "NS.predicate")
            coder.encode(yes, forKey: "NS.left")
            coder.encode(no, forKey: "NS.right")
        case .evaluatedObject, .abstract(.anyKey): break
        case .block: preconditionFailure("Block expressions cannot be encoded")
        case .abstract, .index, .assignment: nashiUnimplemented("NSExpression.encode(with:)")
        }
    }

    // docs/spec/Foundation/NSPredicate.md, C3 (`copy_expression`).
    open class var supportsSecureCoding: Bool { true }

    @frozen
    public struct ExpressionType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ value: UInt) { rawValue = value }

        public static let constantValue = ExpressionType(0)
        public static let evaluatedObject = ExpressionType(1)
        public static let variable = ExpressionType(2)
        public static let keyPath = ExpressionType(3)
        public static let function = ExpressionType(4)
        public static let unionSet = ExpressionType(5)
        public static let intersectSet = ExpressionType(6)
        public static let minusSet = ExpressionType(7)
        public static let subquery = ExpressionType(13)
        public static let aggregate = ExpressionType(14)
        public static let anyKey = ExpressionType(15)
        public static let block = ExpressionType(19)
        public static let conditional = ExpressionType(20)
    }
}
