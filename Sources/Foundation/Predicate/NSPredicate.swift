// SPDX-License-Identifier: Apache-2.0
// Predicate objects and collection filtering. See docs/spec/Foundation/NSPredicate.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

internal enum PredicateBody {
    case value(Bool)
    case block((Any?, [String: Any]?) -> Bool)
    case comparison(NSExpression, NSExpression, NSComparisonPredicate.Modifier,
                    NSComparisonPredicate.Operator, NSComparisonPredicate.Options, Selector?)
    case compound(NSCompoundPredicate.LogicalType, [NSPredicate])
    case uti(NSExpression, NSExpression, conforms: Bool)
}

@objc(NSPredicate)
open class NSPredicate: NSObject, NSCopying, NSSecureCoding, SharedInstanceInitializable {
    internal let body: PredicateBody
    fileprivate var evaluationAllowed = true

    internal init(body: PredicateBody) {
        self.body = body
        super.init()
    }

    public convenience init(format predicateFormat: String, argumentArray arguments: [Any]?) {
        self.init(parsed: PredicateParser(predicateFormat, arguments ?? []).parsePredicate())
    }

    public convenience init(format predicateFormat: String, arguments argList: CVaListPointer) {
        self.init(parsed: PredicateParser(predicateFormat, argList).parsePredicate())
    }

    private convenience init(parsed body: PredicateBody) {
        if Self.self == NSPredicate.self {
            self.init(shared: unsafeDowncast(NSPredicate.concrete(body), to: Self.self))
        } else {
            self.init(body: body)
        }
    }

    internal static func concrete(_ body: PredicateBody) -> NSPredicate {
        switch body {
        case .comparison: NSComparisonPredicate(body: body)
        case .compound: NSCompoundPredicate(body: body)
        case .value: ConstantPredicate(body: body)
        default: NSPredicate(body: body)
        }
    }

    public convenience init(value: Bool) {
        self.init(parsed: .value(value))
    }

    public init(block: @escaping (Any?, [String: Any]?) -> Bool) {
        body = .block(block)
        super.init()
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        guard let body = NSPredicate.decodeBody(coder) else { return nil }
        self.init(parsed: body)
        evaluationAllowed = !coder.requiresSecureCoding
    }

    fileprivate static func decodeBody(_ coder: NSCoder) -> PredicateBody? {
        switch coder.decodeInteger(forKey: "NS.kind") {
        case 0:
            guard coder.containsValue(forKey: "NS.value") else { return nil }
            return .value(coder.decodeBool(forKey: "NS.value"))
        case 1:
            guard let left = coder.decodeObject(of: NSExpression.self, forKey: "NS.left"),
                  let right = coder.decodeObject(of: NSExpression.self, forKey: "NS.right"),
                  let modifier = NSComparisonPredicate.Modifier(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NS.modifier"))),
                  let op = NSComparisonPredicate.Operator(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NS.operator")))
            else { return nil }
            let options = NSComparisonPredicate.Options(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NS.options")))
            let selector = coder.containsValue(forKey: "NS.selector")
                ? coder.decodeObject(of: NSString.self, forKey: "NS.selector").map { Selector($0 as String) } : nil
            return .comparison(left, right, modifier, op, options, selector)
        case 2:
            guard let type = NSCompoundPredicate.LogicalType(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NS.type"))),
                  let children = coder.decodeObject(of: [NSArray.self, NSPredicate.self], forKey: "NS.children") as? [NSPredicate],
                  type != .not || !children.isEmpty
            else { return nil }
            return .compound(type, children)
        case 3:
            guard let left = coder.decodeObject(of: NSExpression.self, forKey: "NS.left"),
                  let right = coder.decodeObject(of: NSExpression.self, forKey: "NS.right")
            else { return nil }
            return .uti(left, right, conforms: coder.decodeBool(forKey: "NS.conforms"))
        default: return nil
        }
    }

    open func withSubstitutionVariables(_ variables: [String: Any]) -> Self {
        let result: NSPredicate
        switch body {
        case let .comparison(left, right, modifier, op, options, selector):
            result = NSComparisonPredicate(body: .comparison(left.binding(variables), right.binding(variables),
                                                             modifier, op, options, selector))
        case let .compound(type, children):
            result = NSCompoundPredicate(type: type, subpredicates: children.map { $0.withSubstitutionVariables(variables) })
        case let .block(block):
            result = NSPredicate(block: block)
        case let .uti(left, right, conforms):
            result = NSPredicate(body: .uti(left.binding(variables), right.binding(variables), conforms: conforms))
        case .value: result = self
        }
        if !evaluationAllowed { result.evaluationAllowed = false }
        return result as! Self
    }

    open func evaluate(with object: Any?) -> Bool {
        evaluate(with: object, substitutionVariables: nil)
    }

    open func evaluate(with object: Any?, substitutionVariables bindings: [String: Any]?) -> Bool {
        precondition(evaluationAllowed, "Decoded predicate requires allowEvaluation()")
        switch body {
        case let .value(value): return value
        case let .block(block): return block(object, bindings)
        case let .uti(left, right, conforms):
            let context = bindings.map { NSMutableDictionary(dictionary: $0) }
            guard let lhs = left.expressionValue(with: object, context: context) as? String,
                  let rhs = right.expressionValue(with: object, context: context) as? String
            else { preconditionFailure("UTI comparisons require strings") }
            if lhs.lowercased() == rhs.lowercased() { return true }
            if conforms { nashiUnimplemented("NSPredicate.UTI-CONFORMS-TO") }
            return false
        case let .comparison(left, right, modifier, op, options, selector):
            let context = bindings.map { NSMutableDictionary(dictionary: $0) }
            let lhs = left.expressionValue(with: object, context: context)
            let rhs = right.expressionValue(with: object, context: context)
            if modifier == .direct { return predicateCompare(lhs, rhs, op, options, selector) }
            guard let elements = predicateElements(lhs, dictionary: false) else {
                preconditionFailure("Quantified predicate requires a collection")
            }
            if modifier == .all {
                return elements.allSatisfy { predicateCompare($0, rhs, op, options, selector) }
            }
            return elements.contains { predicateCompare($0, rhs, op, options, selector) }
        case let .compound(type, children):
            func matches(_ child: NSPredicate) -> Bool {
                if let bindings { return child.evaluate(with: object, substitutionVariables: bindings) }
                return child.evaluate(with: object)
            }
            switch type {
            case .not: return !matches(children[0])
            case .and: return children.allSatisfy(matches)
            case .or: return children.contains(where: matches)
            default: preconditionFailure("Unknown compound predicate type")
            }
        }
    }

    open var predicateFormat: String {
        switch body {
        case let .value(value): return value ? "TRUEPREDICATE" : "FALSEPREDICATE"
        case .block: return "BLOCKPREDICATE"
        case let .comparison(left, right, modifier, op, options, selector):
            let prefix = modifier == .any ? "ANY " : modifier == .all ? "ALL " : ""
            var operation = selector.map(NSStringFromSelector) ?? op.spelling
            let letters = (options.contains(.caseInsensitive) ? "c" : "")
                + (options.contains(.diacriticInsensitive) ? "d" : "")
                + (options.contains(.normalized) ? "n" : "")
            if !letters.isEmpty { operation += "[\(letters)]" }
            return "\(prefix)\(left) \(operation) \(right)"
        case let .uti(left, right, conforms):
            return "\(left) \(conforms ? "UTI-CONFORMS-TO" : "UTI-EQUALS") \(right)"
        case let .compound(type, children):
            if children.isEmpty { return type == .and ? "TRUEPREDICATE" : "FALSEPREDICATE" }
            let keyword = type == .not ? "NOT" : type == .and ? "AND" : "OR"
            let parts = children.map { child in
                if case let .compound(other, grandchildren) = child.body, other != type, grandchildren.count > 1 {
                    return "(\(child.predicateFormat))"
                }
                return child.predicateFormat
            }
            if parts.count == 1, type == .not { return "NOT " + parts[0] }
            return parts.joined(separator: " \(keyword) ")
        }
    }

    open override var description: String { predicateFormat }
    open override var debugDescription: String { predicateFormat }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSPredicate else { return false }
        if self === other { return true }
        if case .block = body { return false }
        if case .block = other.body { return false }
        return predicateFormat == other.predicateFormat
    }

    open override var hash: Int {
        if case .block = body { return ObjectIdentifier(self).hashValue }
        return predicateFormat.hashValue
    }

    open func allowEvaluation() {
        evaluationAllowed = true
        switch body {
        case let .compound(_, children): children.forEach { $0.allowEvaluation() }
        case let .comparison(left, right, _, _, _, _), let .uti(left, right, _):
            left.allowEvaluation()
            right.allowEvaluation()
        default: break
        }
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        let result: NSPredicate
        switch body {
        case .value: return self
        case let .block(block): result = NSPredicate(block: block)
        case .comparison: result = NSComparisonPredicate(body: body)
        case .compound: result = NSCompoundPredicate(body: body)
        case .uti: result = NSPredicate(body: body)
        }
        result.evaluationAllowed = evaluationAllowed
        return result
    }

    open func encode(with coder: NSCoder) {
        switch body {
        case let .value(value):
            coder.encode(0, forKey: "NS.kind")
            coder.encode(value, forKey: "NS.value")
        case let .comparison(left, right, modifier, op, options, selector):
            coder.encode(1, forKey: "NS.kind")
            coder.encode(left, forKey: "NS.left")
            coder.encode(right, forKey: "NS.right")
            coder.encode(Int(bitPattern: modifier.rawValue), forKey: "NS.modifier")
            coder.encode(Int(bitPattern: op.rawValue), forKey: "NS.operator")
            coder.encode(Int(bitPattern: options.rawValue), forKey: "NS.options")
            if let selector { coder.encode(NSStringFromSelector(selector), forKey: "NS.selector") }
        case let .compound(type, children):
            coder.encode(2, forKey: "NS.kind")
            coder.encode(Int(bitPattern: type.rawValue), forKey: "NS.type")
            coder.encode(children, forKey: "NS.children")
        case let .uti(left, right, conforms):
            coder.encode(3, forKey: "NS.kind")
            coder.encode(left, forKey: "NS.left")
            coder.encode(right, forKey: "NS.right")
            coder.encode(conforms, forKey: "NS.conforms")
        case .block:
            preconditionFailure("Block predicates cannot be encoded")
        }
    }

    // docs/spec/Foundation/NSPredicate.md, C3 (`copy_predicate`).
    open class var supportsSecureCoding: Bool { true }
}

private final class ConstantPredicate: NSPredicate {
    override var classForCoder: AnyClass { NSPredicate.self }
}

extension NSPredicate {
    public convenience init(format predicateFormat: String, _ args: any CVarArg...) {
        self.init(format: predicateFormat, argumentArray: args)
    }
}

@objc(NSComparisonPredicate)
open class NSComparisonPredicate: NSPredicate {
    internal override init(body: PredicateBody) { super.init(body: body) }

    public init(leftExpression lhs: NSExpression, rightExpression rhs: NSExpression, modifier: Modifier,
                type: Operator, options: Options = []) {
        super.init(body: .comparison(lhs, rhs, modifier, type, options, nil))
    }

    public init(leftExpression lhs: NSExpression, rightExpression rhs: NSExpression, customSelector selector: Selector) {
        super.init(body: .comparison(lhs, rhs, .direct, .customSelector, [], selector))
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        guard let body = NSPredicate.decodeBody(coder), case .comparison = body else { return nil }
        self.init(body: body)
        evaluationAllowed = !coder.requiresSecureCoding
    }

    private var comparison: (NSExpression, NSExpression, Modifier, Operator, Options, Selector?) {
        guard case let .comparison(left, right, modifier, op, options, selector) = body else {
            preconditionFailure("Invalid comparison predicate")
        }
        return (left, right, modifier, op, options, selector)
    }

    open var predicateOperatorType: Operator { comparison.3 }
    open var comparisonPredicateModifier: Modifier { comparison.2 }
    open var leftExpression: NSExpression { comparison.0 }
    open var rightExpression: NSExpression { comparison.1 }
    open var customSelector: Selector? {
        let (_, _, _, op, _, selector) = comparison
        let name: String
        switch op {
        case .lessThan, .lessThanOrEqualTo, .greaterThan, .greaterThanOrEqualTo, .between:
            name = "compare:"
        case .equalTo, .notEqualTo: name = "isEqual:"
        case .matches: name = "matches:"
        case .like: name = "like:"
        case .beginsWith, .endsWith: name = "rangeOfString:options:"
        case .in, .contains: name = "containsObject:"
        default: return selector
        }
        return NSSelectorFromString(name)
    }
    open var options: Options { comparison.4 }

    @frozen
    public struct Modifier: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ value: UInt) { rawValue = value }

        public static let direct = Modifier(0)
        public static let all = Modifier(1)
        public static let any = Modifier(2)
    }

    @frozen
    public struct Operator: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ value: UInt) { rawValue = value }

        public static let lessThan = Operator(0)
        public static let lessThanOrEqualTo = Operator(1)
        public static let greaterThan = Operator(2)
        public static let greaterThanOrEqualTo = Operator(3)
        public static let equalTo = Operator(4)
        public static let notEqualTo = Operator(5)
        public static let matches = Operator(6)
        public static let like = Operator(7)
        public static let beginsWith = Operator(8)
        public static let endsWith = Operator(9)
        public static let `in` = Operator(10)
        public static let customSelector = Operator(11)
        public static let contains = Operator(99)
        public static let between = Operator(100)

        internal var spelling: String {
            switch self {
            case .lessThan: "<"
            case .lessThanOrEqualTo: "<="
            case .greaterThan: ">"
            case .greaterThanOrEqualTo: ">="
            case .equalTo: "=="
            case .notEqualTo: "!="
            case .matches: "MATCHES"
            case .like: "LIKE"
            case .beginsWith: "BEGINSWITH"
            case .endsWith: "ENDSWITH"
            case .in: "IN"
            case .customSelector: "CUSTOMSELECTOR"
            case .contains: "CONTAINS"
            case .between: "BETWEEN"
            default: preconditionFailure("Unknown predicate operator")
            }
        }
    }

    @frozen
    public struct Options: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static let caseInsensitive = Options(rawValue: 1)
        public static let diacriticInsensitive = Options(rawValue: 2)
        public static let normalized = Options(rawValue: 4)
    }
}

@objc(NSCompoundPredicate)
open class NSCompoundPredicate: NSPredicate {
    internal override init(body: PredicateBody) { super.init(body: body) }

    public init(type: LogicalType, subpredicates: [NSPredicate]) {
        precondition(type != .not || !subpredicates.isEmpty, "NOT requires a subpredicate")
        super.init(body: .compound(type, subpredicates))
    }

    public convenience init(andPredicateWithSubpredicates subpredicates: [NSPredicate]) {
        self.init(type: .and, subpredicates: subpredicates)
    }

    public convenience init(orPredicateWithSubpredicates subpredicates: [NSPredicate]) {
        self.init(type: .or, subpredicates: subpredicates)
    }

    public convenience init(notPredicateWithSubpredicate predicate: NSPredicate) {
        self.init(type: .not, subpredicates: [predicate])
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        guard let body = NSPredicate.decodeBody(coder), case .compound = body else { return nil }
        self.init(body: body)
        evaluationAllowed = !coder.requiresSecureCoding
    }

    open var compoundPredicateType: LogicalType {
        guard case let .compound(type, _) = body else { preconditionFailure("Invalid compound predicate") }
        return type
    }

    open var subpredicates: [Any] {
        guard case let .compound(_, children) = body else { preconditionFailure("Invalid compound predicate") }
        return children
    }

    @frozen
    public struct LogicalType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }
        private init(_ value: UInt) { rawValue = value }

        public static let not = LogicalType(0)
        public static let and = LogicalType(1)
        public static let or = LogicalType(2)
    }
}

extension NSArray {
    public func filtered(using predicate: NSPredicate) -> [Any] {
        (0..<count).map { object(at: $0) }.filter { predicate.evaluate(with: $0) }
    }
}

extension NSMutableArray {
    public func filter(using predicate: NSPredicate) {
        let objects = (0..<count).map { object(at: $0) }
        removeObjects(at: IndexSet(objects.indices.filter { !predicate.evaluate(with: objects[$0]) }))
    }
}

extension NSSet {
    public func filtered(using predicate: NSPredicate) -> Set<AnyHashable> {
        Set(allObjects.filter { predicate.evaluate(with: $0) }.map { $0 as! AnyHashable })
    }
}

extension NSMutableSet {
    public func filter(using predicate: NSPredicate) {
        let rejected = allObjects.filter { !predicate.evaluate(with: $0) }
        for object in rejected { remove(object) }
    }
}

extension NSOrderedSet {
    public func filtered(using p: NSPredicate) -> NSOrderedSet {
        NSOrderedSet(array: array.filter { p.evaluate(with: $0) })
    }
}

extension NSMutableOrderedSet {
    public func filter(using p: NSPredicate) {
        let objects = array
        removeObjects(at: IndexSet(objects.indices.filter { !p.evaluate(with: objects[$0]) }))
    }
}
