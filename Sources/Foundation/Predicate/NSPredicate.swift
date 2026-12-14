// SPDX-License-Identifier: Apache-2.0
// NSPredicate, NSComparisonPredicate, NSCompoundPredicate, NSExpression and the members of the
// collection classes that filter with a predicate (docs/spec/Foundation/NSPredicate.md, "What
// Nashi declares"). Declared from https://developer.apple.com/documentation/foundation/nspredicate,
// .../nscomparisonpredicate, .../nscompoundpredicate, .../nsexpression and the pages of their
// members; every body is unimplemented.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

// MARK: - NSPredicate

@objc(NSPredicate)
open class NSPredicate: NSObject, NSCopying, NSSecureCoding {
    public init(format predicateFormat: String, argumentArray arguments: [Any]?) {
        nashiUnimplemented("NSPredicate.init(format:argumentArray:)")
    }

    public init(format predicateFormat: String, arguments argList: CVaListPointer) {
        nashiUnimplemented("NSPredicate.init(format:arguments:)")
    }

    public init(value: Bool) {
        nashiUnimplemented("NSPredicate.init(value:)")
    }

    public init(block: @escaping (Any?, [String: Any]?) -> Bool) {
        nashiUnimplemented("NSPredicate.init(block:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSPredicate.init(coder:)")
    }

    open func withSubstitutionVariables(_ variables: [String: Any]) -> Self {
        nashiUnimplemented("NSPredicate.withSubstitutionVariables(_:)")
    }

    open func evaluate(with object: Any?) -> Bool {
        nashiUnimplemented("NSPredicate.evaluate(with:)")
    }

    open func evaluate(with object: Any?, substitutionVariables bindings: [String: Any]?) -> Bool {
        nashiUnimplemented("NSPredicate.evaluate(with:substitutionVariables:)")
    }

    open var predicateFormat: String {
        nashiUnimplemented("NSPredicate.predicateFormat")
    }

    open func allowEvaluation() {
        nashiUnimplemented("NSPredicate.allowEvaluation()")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSPredicate.copy(with:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSPredicate.encode(with:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSPredicate.supportsSecureCoding")
    }
}

extension NSPredicate {
    public convenience init(format predicateFormat: String, _ args: any CVarArg...) {
        nashiUnimplemented("NSPredicate.init(format:_:)")
    }
}

// MARK: - NSComparisonPredicate

@objc(NSComparisonPredicate)
open class NSComparisonPredicate: NSPredicate, @unchecked Sendable {
    public init(leftExpression lhs: NSExpression, rightExpression rhs: NSExpression, modifier: NSComparisonPredicate.Modifier, type: NSComparisonPredicate.Operator, options: NSComparisonPredicate.Options = []) {
        nashiUnimplemented("NSComparisonPredicate.init(leftExpression:rightExpression:modifier:type:options:)")
    }

    public init(leftExpression lhs: NSExpression, rightExpression rhs: NSExpression, customSelector selector: Selector) {
        nashiUnimplemented("NSComparisonPredicate.init(leftExpression:rightExpression:customSelector:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSComparisonPredicate.init(coder:)")
    }

    open var predicateOperatorType: NSComparisonPredicate.Operator {
        nashiUnimplemented("NSComparisonPredicate.predicateOperatorType")
    }

    open var comparisonPredicateModifier: NSComparisonPredicate.Modifier {
        nashiUnimplemented("NSComparisonPredicate.comparisonPredicateModifier")
    }

    open var leftExpression: NSExpression {
        nashiUnimplemented("NSComparisonPredicate.leftExpression")
    }

    open var rightExpression: NSExpression {
        nashiUnimplemented("NSComparisonPredicate.rightExpression")
    }

    open var customSelector: Selector? {
        nashiUnimplemented("NSComparisonPredicate.customSelector")
    }

    open var options: NSComparisonPredicate.Options {
        nashiUnimplemented("NSComparisonPredicate.options")
    }
}

extension NSComparisonPredicate {
    public enum Modifier: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case direct
        case all
        case any

        public init?(rawValue: UInt) {
            nashiUnimplemented("NSComparisonPredicate.Modifier.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("NSComparisonPredicate.Modifier.rawValue")
        }
    }

    public enum Operator: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case lessThan
        case lessThanOrEqualTo
        case greaterThan
        case greaterThanOrEqualTo
        case equalTo
        case notEqualTo
        case matches
        case like
        case beginsWith
        case endsWith
        case `in`
        case customSelector
        case contains
        case between

        public init?(rawValue: UInt) {
            nashiUnimplemented("NSComparisonPredicate.Operator.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("NSComparisonPredicate.Operator.rawValue")
        }
    }

    public struct Options: OptionSet, Sendable, BitwiseCopyable {
        public var rawValue: UInt {
            nashiUnimplemented("NSComparisonPredicate.Options.rawValue")
        }

        public init(rawValue: UInt) {
            nashiUnimplemented("NSComparisonPredicate.Options.init(rawValue:)")
        }

        public static var caseInsensitive: NSComparisonPredicate.Options {
            nashiUnimplemented("NSComparisonPredicate.Options.caseInsensitive")
        }

        public static var diacriticInsensitive: NSComparisonPredicate.Options {
            nashiUnimplemented("NSComparisonPredicate.Options.diacriticInsensitive")
        }

        public static var normalized: NSComparisonPredicate.Options {
            nashiUnimplemented("NSComparisonPredicate.Options.normalized")
        }
    }
}

// MARK: - NSCompoundPredicate

@objc(NSCompoundPredicate)
open class NSCompoundPredicate: NSPredicate, @unchecked Sendable {
    public init(type: NSCompoundPredicate.LogicalType, subpredicates: [NSPredicate]) {
        nashiUnimplemented("NSCompoundPredicate.init(type:subpredicates:)")
    }

    public init(andPredicateWithSubpredicates subpredicates: [NSPredicate]) {
        nashiUnimplemented("NSCompoundPredicate.init(andPredicateWithSubpredicates:)")
    }

    public init(orPredicateWithSubpredicates subpredicates: [NSPredicate]) {
        nashiUnimplemented("NSCompoundPredicate.init(orPredicateWithSubpredicates:)")
    }

    public init(notPredicateWithSubpredicate predicate: NSPredicate) {
        nashiUnimplemented("NSCompoundPredicate.init(notPredicateWithSubpredicate:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSCompoundPredicate.init(coder:)")
    }

    open var compoundPredicateType: NSCompoundPredicate.LogicalType {
        nashiUnimplemented("NSCompoundPredicate.compoundPredicateType")
    }

    open var subpredicates: [Any] {
        nashiUnimplemented("NSCompoundPredicate.subpredicates")
    }
}

extension NSCompoundPredicate {
    public enum LogicalType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case not
        case and
        case or

        public init?(rawValue: UInt) {
            nashiUnimplemented("NSCompoundPredicate.LogicalType.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("NSCompoundPredicate.LogicalType.rawValue")
        }
    }
}

// MARK: - NSExpression

@objc(NSExpression)
open class NSExpression: NSObject, NSCopying, NSSecureCoding {
    public init(expressionType type: NSExpression.ExpressionType) {
        nashiUnimplemented("NSExpression.init(expressionType:)")
    }

    public init(format expressionFormat: String, argumentArray arguments: [Any]) {
        nashiUnimplemented("NSExpression.init(format:argumentArray:)")
    }

    public init(format expressionFormat: String, arguments argList: CVaListPointer) {
        nashiUnimplemented("NSExpression.init(format:arguments:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSExpression.init(coder:)")
    }

    public init(forConstantValue obj: Any?) {
        nashiUnimplemented("NSExpression.init(forConstantValue:)")
    }

    open class func expressionForEvaluatedObject() -> NSExpression {
        nashiUnimplemented("NSExpression.expressionForEvaluatedObject()")
    }

    public init(forKeyPath keyPath: String) {
        nashiUnimplemented("NSExpression.init(forKeyPath:)")
    }

    public init(forVariable string: String) {
        nashiUnimplemented("NSExpression.init(forVariable:)")
    }

    open class func expressionForAnyKey() -> NSExpression {
        nashiUnimplemented("NSExpression.expressionForAnyKey()")
    }

    public init(forAggregate subexpressions: [NSExpression]) {
        nashiUnimplemented("NSExpression.init(forAggregate:)")
    }

    public init(forUnionSet left: NSExpression, with right: NSExpression) {
        nashiUnimplemented("NSExpression.init(forUnionSet:with:)")
    }

    public init(forIntersectSet left: NSExpression, with right: NSExpression) {
        nashiUnimplemented("NSExpression.init(forIntersectSet:with:)")
    }

    public init(forMinusSet left: NSExpression, with right: NSExpression) {
        nashiUnimplemented("NSExpression.init(forMinusSet:with:)")
    }

    public init(forSubquery expression: NSExpression, usingIteratorVariable variable: String, predicate: NSPredicate) {
        nashiUnimplemented("NSExpression.init(forSubquery:usingIteratorVariable:predicate:)")
    }

    public init(forConditional predicate: NSPredicate, trueExpression: NSExpression, falseExpression: NSExpression) {
        nashiUnimplemented("NSExpression.init(forConditional:trueExpression:falseExpression:)")
    }

    public init(block: @escaping (Any?, [NSExpression], NSMutableDictionary?) -> Any, arguments: [NSExpression]?) {
        nashiUnimplemented("NSExpression.init(block:arguments:)")
    }

    public init(forBlock block: @escaping (Any?, [NSExpression], NSMutableDictionary?) -> Any, arguments: [NSExpression]?) {
        nashiUnimplemented("NSExpression.init(forBlock:arguments:)")
    }

    public init(forFunction name: String, arguments parameters: [Any]) {
        nashiUnimplemented("NSExpression.init(forFunction:arguments:)")
    }

    public init(forFunction target: NSExpression, selectorName name: String, arguments parameters: [Any]?) {
        nashiUnimplemented("NSExpression.init(forFunction:selectorName:arguments:)")
    }

    open var expressionType: NSExpression.ExpressionType {
        nashiUnimplemented("NSExpression.expressionType")
    }

    open var constantValue: Any? {
        nashiUnimplemented("NSExpression.constantValue")
    }

    open var keyPath: String {
        nashiUnimplemented("NSExpression.keyPath")
    }

    open var function: String {
        nashiUnimplemented("NSExpression.function")
    }

    open var variable: String {
        nashiUnimplemented("NSExpression.variable")
    }

    open var operand: NSExpression {
        nashiUnimplemented("NSExpression.operand")
    }

    open var arguments: [NSExpression]? {
        nashiUnimplemented("NSExpression.arguments")
    }

    open var collection: Any {
        nashiUnimplemented("NSExpression.collection")
    }

    open var predicate: NSPredicate {
        nashiUnimplemented("NSExpression.predicate")
    }

    open var left: NSExpression {
        nashiUnimplemented("NSExpression.left")
    }

    open var right: NSExpression {
        nashiUnimplemented("NSExpression.right")
    }

    open var `true`: NSExpression {
        nashiUnimplemented("NSExpression.true")
    }

    open var `false`: NSExpression {
        nashiUnimplemented("NSExpression.false")
    }

    open var expressionBlock: (Any?, [NSExpression], NSMutableDictionary?) -> Any {
        nashiUnimplemented("NSExpression.expressionBlock")
    }

    open func expressionValue(with object: Any?, context: NSMutableDictionary?) -> Any? {
        nashiUnimplemented("NSExpression.expressionValue(with:context:)")
    }

    open func allowEvaluation() {
        nashiUnimplemented("NSExpression.allowEvaluation()")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSExpression.copy(with:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSExpression.encode(with:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSExpression.supportsSecureCoding")
    }
}

extension NSExpression {
    public convenience init(format expressionFormat: String, _ args: any CVarArg...) {
        nashiUnimplemented("NSExpression.init(format:_:)")
    }

    public convenience init<Root, Value>(forKeyPath keyPath: KeyPath<Root, Value>) {
        nashiUnimplemented("NSExpression.init(forKeyPath:)")
    }

    public enum ExpressionType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case constantValue
        case evaluatedObject
        case variable
        case keyPath
        case function
        case unionSet
        case intersectSet
        case minusSet
        case subquery
        case aggregate
        case anyKey
        case block
        case conditional

        public init?(rawValue: UInt) {
            nashiUnimplemented("NSExpression.ExpressionType.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("NSExpression.ExpressionType.rawValue")
        }
    }
}

// MARK: - Filtering collections

extension NSArray {
    public func filtered(using predicate: NSPredicate) -> [Any] {
        nashiUnimplemented("NSArray.filtered(using:)")
    }
}

extension NSMutableArray {
    public func filter(using predicate: NSPredicate) {
        nashiUnimplemented("NSMutableArray.filter(using:)")
    }
}

extension NSSet {
    public func filtered(using predicate: NSPredicate) -> Set<AnyHashable> {
        nashiUnimplemented("NSSet.filtered(using:)")
    }
}

extension NSMutableSet {
    public func filter(using predicate: NSPredicate) {
        nashiUnimplemented("NSMutableSet.filter(using:)")
    }
}

extension NSOrderedSet {
    public func filtered(using p: NSPredicate) -> NSOrderedSet {
        nashiUnimplemented("NSOrderedSet.filtered(using:)")
    }
}

extension NSMutableOrderedSet {
    public func filter(using p: NSPredicate) {
        nashiUnimplemented("NSMutableOrderedSet.filter(using:)")
    }
}
