// SPDX-License-Identifier: Apache-2.0
// Comparison, key paths, and predefined functions. See docs/spec/Foundation/NSPredicate.md.

import ObjectiveC
import FoundationEssentials
import Glibc
internal import NashiRuntime

internal func predicateElements(_ value: Any?, dictionary: Bool = true) -> [Any]? {
    if let array = value as? NSArray { return (0..<array.count).map { array.object(at: $0) } }
    if let set = value as? NSSet { return set.allObjects }
    if let ordered = value as? NSOrderedSet { return ordered.array }
    if dictionary, let map = value as? NSDictionary { return map.allValues }
    return nil
}

internal func predicateBindings(_ context: NSMutableDictionary?) -> [String: Any] {
    guard let context else { return [:] }
    var bindings: [String: Any] = [:]
    for case let key as String in context.allKeys { bindings[key] = context.object(forKey: key) }
    return bindings
}

internal func predicateKeyPath(_ value: Any?, _ path: String) -> Any? {
    guard let value, !(value is NSNull) else { return nil }
    guard let object = value as? NSObject else { preconditionFailure("Predicate key path requires KVC") }
    let components = path.split(separator: ".", omittingEmptySubsequences: false)
        .map { $0.hasPrefix("#") ? String($0.dropFirst()) : String($0) }
    return object.value(forKeyPath: components.joined(separator: "."))
}

private func predicateStringOptions(_ options: NSComparisonPredicate.Options) -> NSString.CompareOptions {
    if options.contains(.normalized) { return .literal }
    var flags: NSString.CompareOptions = []
    if options.contains(.caseInsensitive) { flags.insert(.caseInsensitive) }
    if options.contains(.diacriticInsensitive) {
        flags.insert(.diacriticInsensitive)
    } else if options.contains(.caseInsensitive) {
        flags.insert(.literal)
    }
    return flags
}

private func predicateOrder(_ left: Any, _ right: Any, _ options: NSComparisonPredicate.Options) -> ComparisonResult {
    if let a = left as? String, let b = right as? String {
        return (a as NSString).compare(b, options: predicateStringOptions(options))
    }
    if let a = left as? NSNumber, let b = right as? NSNumber {
        // Predicate ordering places NaN between negative numbers and zero (memo E1).
        let (lhs, rhs) = (a.doubleValue, b.doubleValue)
        if lhs.isNaN && rhs < 0 { return .orderedDescending }
        if lhs < 0 && rhs.isNaN { return .orderedAscending }
        return a.compare(b)
    }
    if let a = left as? Date, let b = right as? Date {
        return a < b ? .orderedAscending : a > b ? .orderedDescending : .orderedSame
    }
    preconditionFailure("Incompatible predicate ordering operands")
}

private func predicateEqual(_ left: Any?, _ right: Any?, _ options: NSComparisonPredicate.Options) -> Bool {
    let leftNull = left == nil || left is NSNull
    let rightNull = right == nil || right is NSNull
    if leftNull || rightNull { return leftNull && rightNull }
    if let a = left as? String, let b = right as? String {
        if options.intersection([.caseInsensitive, .diacriticInsensitive]).isEmpty || options.contains(.normalized) {
            return a.utf16.elementsEqual(b.utf16)
        }
        return (a as NSString).compare(b, options: predicateStringOptions(options)) == .orderedSame
    }
    if let a = left as? NSObject { return a.isEqual(right) }
    if let a = left as? AnyHashable, let b = right as? AnyHashable { return a == b }
    return false
}

private func likePattern(_ glob: String) -> String {
    var pattern = ""
    var escaped = false
    for character in glob {
        if escaped {
            pattern += NSRegularExpression.escapedPattern(for: String(character))
            escaped = false
        } else {
            switch character {
            case "\\": escaped = true
            case "*": pattern += "(?:\\X)*"
            case "?": pattern += "\\X"
            default: pattern += NSRegularExpression.escapedPattern(for: String(character))
            }
        }
    }
    if escaped { pattern += "\\\\" }
    return pattern
}

private func predicateMethod(_ object: NSObject, _ selector: Selector, arity: Int,
                             returning resultCodes: String) -> Method? {
    guard let method = class_getInstanceMethod(object_getClass(object), selector),
          Int(method_getNumberOfArguments(method)) == arity + 2 else { return nil }
    let returnType = method_copyReturnType(method)
    defer { free(returnType) }
    func code(_ text: UnsafePointer<CChar>) -> Character? {
        String(cString: text).first { !"rnNoORV".contains($0) }
    }
    guard let returnCode = code(returnType), resultCodes.contains(returnCode) else { return nil }
    for index in 0..<arity {
        guard let argument = method_copyArgumentType(method, UInt32(index + 2)) else { return nil }
        defer { free(argument) }
        guard code(argument) == "@" else { return nil }
    }
    return method
}

private func predicateBoolMethod(_ left: Any, _ right: Any?, _ selector: Selector) -> Bool {
    if let object = left as? NSObject,
       let method = predicateMethod(object, selector, arity: 1, returning: "Bc") {
        typealias Call = @convention(c) (AnyObject, Selector, AnyObject?) -> ObjCBool
        let call = unsafeBitCast(method_getImplementation(method), to: Call.self)
        return call(object, selector, right.map { $0 as AnyObject }).boolValue
    }
    preconditionFailure("Invalid predicate comparison selector")
}

internal func predicateCompare(_ lhs: Any?, _ rhs: Any?, _ op: NSComparisonPredicate.Operator,
                               _ options: NSComparisonPredicate.Options, _ selector: Selector? = nil) -> Bool {
    if op == .equalTo || op == .notEqualTo {
        return predicateEqual(lhs, rhs, options) == (op == .equalTo)
    }
    if op == .in { return predicateCompare(rhs, lhs, .contains, options) }
    guard let lhs, !(lhs is NSNull), let rhs, !(rhs is NSNull) else { return false }
    switch op {
    case .lessThan: return predicateOrder(lhs, rhs, options) == .orderedAscending
    case .lessThanOrEqualTo: return predicateOrder(lhs, rhs, options) != .orderedDescending
    case .greaterThan: return predicateOrder(lhs, rhs, options) == .orderedDescending
    case .greaterThanOrEqualTo: return predicateOrder(lhs, rhs, options) != .orderedAscending
    case .between:
        guard let bounds = rhs as? NSArray, bounds.count == 2 else {
            preconditionFailure("BETWEEN requires an array of two bounds")
        }
        let a = predicateOrder(lhs, bounds.object(at: 0), options)
        let b = predicateOrder(lhs, bounds.object(at: 1), options)
        return a == .orderedSame || b == .orderedSame || a != b
    case .contains, .beginsWith, .endsWith:
        if op == .contains, let elements = predicateElements(lhs) {
            return elements.contains { predicateEqual($0, rhs, options) }
        }
        guard let left = lhs as? NSString, let right = rhs as? String else {
            preconditionFailure("Invalid predicate substring operands")
        }
        guard left.length > 0, !right.isEmpty else { return false }
        var flags = predicateStringOptions(options)
        if op == .beginsWith { flags.insert(.anchored) }
        if op == .endsWith { flags.formUnion([.anchored, .backwards]) }
        return left.range(of: right, options: flags).location != NSNotFound
    case .matches, .like:
        guard let left = lhs as? String, let right = rhs as? String else {
            preconditionFailure("Invalid predicate pattern operands")
        }
        if op == .like && right.isEmpty { return false }
        let pattern = op == .like ? likePattern(right) : right
        let flags: NSRegularExpression.Options = options.contains(.caseInsensitive) ? .caseInsensitive : []
        guard let regex = try? NSRegularExpression(pattern: "\\A(?:\(pattern))\\z", options: flags) else {
            preconditionFailure("Invalid predicate regular expression")
        }
        return regex.firstMatch(in: left, range: NSRange(location: 0, length: left.utf16.count)) != nil
    case .customSelector:
        guard let selector else { preconditionFailure("Missing predicate comparison selector") }
        return predicateBoolMethod(lhs, rhs, selector)
    default: preconditionFailure("Invalid predicate comparison dispatch")
    }
}

internal func predicateConstantFormat(_ value: Any?) -> String {
    guard let value else { return "nil" }
    if value is NSNull { return "<null>" }
    if let text = value as? String {
        return "\"" + text.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }
    if let date = value as? Date {
        return "CAST(" + String(format: "%f", date.timeIntervalSinceReferenceDate) + ", \"NSDate\")"
    }
    if let number = value as? NSNumber {
        if number.isBoolean { return number.boolValue ? "1" : "0" }
        return number.stringValue
    }
    if let map = value as? NSDictionary {
        let entries = map.allKeys.map { key in
            predicateConstantFormat(key) + " = " + predicateConstantFormat(map.object(forKey: key))
        }.sorted()
        return "{" + entries.joined(separator: ", ") + "}"
    }
    if let elements = predicateElements(value) {
        let entries = elements.map { predicateConstantFormat($0) }
        return "{" + (value is NSSet ? entries.sorted() : entries).joined(separator: ", ") + "}"
    }
    return String(describing: value)
}

internal let predicateArithmetic: [String: (String, Int)] = [
    "add:to:": ("+", 1), "from:subtract:": ("-", 1), "multiply:by:": ("*", 2),
    "divide:by:": ("/", 2), "raise:toPower:": ("**", 3),
]

internal let predicateFunctions: [String: Int] = [
    "sum:": 1, "count:": 1, "min:": 1, "max:": 1, "average:": 1, "median:": 1, "mode:": 1,
    "stddev:": 1, "add:to:": 2, "from:subtract:": 2, "multiply:by:": 2, "divide:by:": 2,
    "modulus:by:": 2, "sqrt:": 1, "log:": 1, "ln:": 1, "raise:toPower:": 2, "exp:": 1,
    "ceiling:": 1, "abs:": 1, "trunc:": 1, "random": 0, "randomn:": 1, "now": 0, "floor:": 1,
    "uppercase:": 1, "lowercase:": 1, "bitwiseAnd:with:": 2, "bitwiseOr:with:": 2,
    "bitwiseXor:with:": 2, "leftshift:by:": 2, "rightshift:by:": 2, "onesComplement:": 1,
    "noindex:": 1, "cast:to:": 2,
]

internal func predicateCast(_ value: Any?, to name: String) -> Any? {
    switch (name, value) {
    case ("NSDate", let number as NSNumber):
        return NSDate(timeIntervalSinceReferenceDate: number.doubleValue)
    case ("NSDate", is String):
        return nil
    case ("NSString", let number as NSNumber):
        return number.stringValue
    case ("NSNumber", let number as NSNumber):
        return number
    case ("NSDecimalNumber", let number as NSNumber):
        let floatingValue = number.doubleValue
        precondition(!floatingValue.isNaN && floatingValue != .infinity, "Unsupported CAST to NSDecimalNumber")
        if floatingValue == -.infinity { return NSDecimalNumber(decimal: .zero) }
        return NSDecimalNumber(decimal: number.decimalValue)
    case ("NSNumber", let string as String):
        if let number = Double(string) { return NSNumber(value: number) }
        nashiUnimplemented("NSExpression.CAST")
    default:
        nashiUnimplemented("NSExpression.CAST")
    }
}

@_silgen_name("_NashiInvokePredicateMethod")
private func invokePredicateMethod(_ method: Method, _ object: NSObject, _ selector: Selector,
                                   _ arguments: UnsafePointer<UnsafeMutableRawPointer?>) -> Unmanaged<AnyObject>?

internal func predicateInvoke(_ value: Any?, _ name: String, _ args: [Any?]) -> Any? {
    guard let object = value as? NSObject else { return nil }
    let selector = Selector(name)
    guard let method = predicateMethod(object, selector, arity: args.count, returning: "@") else {
        preconditionFailure("Invalid expression selector")
    }
    switch args.count {
    case 0: return object.perform(selector)?.takeUnretainedValue()
    case 1: return object.perform(selector, with: args[0])?.takeUnretainedValue()
    case 2: return object.perform(selector, with: args[0], with: args[1])?.takeUnretainedValue()
    default:
        let objects = args.map { $0.map { $0 as AnyObject } }
        let arguments = objects.map { $0.map { Unmanaged.passUnretained($0).toOpaque() } }
        return withExtendedLifetime(objects) {
            arguments.withUnsafeBufferPointer {
                invokePredicateMethod(method, object, selector, $0.baseAddress!).map { $0.takeUnretainedValue() }
            }
        }
    }
}

internal func evaluatePredicateFunction(_ name: String, _ values: [Any?]) -> Any? {
    precondition(predicateFunctions[name] == values.count, "Invalid number of expression arguments")
    func number(_ value: Any?) -> NSNumber {
        guard let number = value as? NSNumber else { preconditionFailure("Expression requires a number") }
        return number
    }
    func integer(_ index: Int) -> Int64 { number(values[index]).int64Value }
    func real(_ index: Int) -> Double { number(values[index]).doubleValue }
    func arithmetic(_ integral: (Int64, Int64) -> Int64,
                    _ unsigned: (UInt64, UInt64) -> UInt64,
                    _ floating: (Double, Double) -> Double) -> NSNumber {
        let left = number(values[0]), right = number(values[1])
        switch (left.contents, right.contents) {
        case let (.integer(a), .integer(b)):
            return NSNumber(value: integral(a, b))
        case (.integer, .unsigned), (.unsigned, .integer), (.unsigned, .unsigned):
            return NSNumber(value: unsigned(left.uint64Value, right.uint64Value))
        default:
            return NSNumber(value: floating(left.doubleValue, right.doubleValue))
        }
    }
    switch name {
    case "now": return NSDate(timeIntervalSinceReferenceDate: RunLoopClock.now().seconds)
    case "random": return NSNumber(value: Double.random(in: 0..<1))
    case "randomn:":
        let limit = integer(0)
        precondition(limit > 0, "Random bound must be positive")
        return NSNumber(value: Int64.random(in: 0..<limit))
    case "cast:to:":
        guard let target = values[1] as? String else { preconditionFailure("CAST requires a type name") }
        return predicateCast(values[0], to: target)
    case "uppercase:", "lowercase:":
        guard let text = values[0] as? String else { preconditionFailure("Expression requires a string") }
        return name == "uppercase:" ? text.uppercased() : text.lowercased()
    case "noindex:": return values[0]
    case "count:", "sum:", "average:", "min:", "max:", "median:", "mode:", "stddev:":
        guard let entries = predicateElements(values[0]) else { preconditionFailure("Expression requires a collection") }
        if name == "count:" { return NSNumber(value: entries.count) }
        return predicateAggregate(name, entries.map(number))
    case "add:to:": return arithmetic(&+, &+, +)
    case "from:subtract:": return arithmetic(&-, &-, -)
    case "multiply:by:": return arithmetic(&*, &*, *)
    case "divide:by:":
        return arithmetic(
            { $1 == 0 ? 0 : $0.dividedReportingOverflow(by: $1).partialValue },
            { $1 == 0 ? 0 : $0 / $1 },
            /
        )
    case "modulus:by:":
        let left = integer(0), right = integer(1)
        return NSNumber(value: right == 0 || right == -1 ? 0 : left % right)
    case "raise:toPower:": return NSNumber(value: pow(real(0), real(1)))
    case "sqrt:": return NSNumber(value: sqrt(real(0)))
    case "log:": return NSNumber(value: log10(real(0)))
    case "ln:": return NSNumber(value: log(real(0)))
    case "exp:": return NSNumber(value: exp(real(0)))
    case "ceiling:": return NSNumber(value: ceil(real(0)))
    case "floor:": return NSNumber(value: floor(real(0)))
    case "abs:": return NSNumber(value: abs(real(0)))
    case "trunc:": return NSNumber(value: real(0).rounded(.towardZero))
    case "bitwiseAnd:with:": return NSNumber(value: integer(0) & integer(1))
    case "bitwiseOr:with:": return NSNumber(value: integer(0) | integer(1))
    case "bitwiseXor:with:": return NSNumber(value: integer(0) ^ integer(1))
    case "leftshift:by:": return NSNumber(value: integer(0) &<< integer(1))
    case "rightshift:by:": return NSNumber(value: integer(0) &>> integer(1))
    case "onesComplement:": return NSNumber(value: ~integer(0))
    default: preconditionFailure("Unknown predicate function")
    }
}

private func predicateAggregate(_ name: String, _ numbers: [NSNumber]) -> Any? {
    if name == "sum:", numbers.isEmpty { return NSNumber(value: Int64(0)) }
    precondition(!numbers.isEmpty, "Expression aggregate requires a nonempty collection")
    func less(_ left: NSNumber, _ right: NSNumber) -> Bool {
        left.compare(right) == .orderedAscending
    }
    switch name {
    case "sum:": return NSNumber(value: numbers.reduce(0.0) { $0 + $1.doubleValue })
    case "average:": return NSNumber(value: numbers.reduce(0.0) { $0 + $1.doubleValue } / Double(numbers.count))
    case "min:": return numbers.min(by: less)
    case "max:": return numbers.max(by: less)
    case "median:":
        let sorted = numbers.sorted(by: less), mid = sorted.count / 2
        if !sorted.count.isMultiple(of: 2) { return sorted[mid] }
        return NSNumber(value: (sorted[mid - 1].doubleValue + sorted[mid].doubleValue) / 2)
    case "mode:":
        let counts = Dictionary(grouping: numbers, by: \.doubleValue).mapValues(\.count)
        let maximum = counts.values.max()
        return counts.keys.filter { counts[$0] == maximum }.sorted().map { NSNumber(value: $0) }
    case "stddev:":
        let mean = numbers.reduce(0.0) { $0 + $1.doubleValue } / Double(numbers.count)
        let squares = numbers.reduce(0.0) {
            let difference = $1.doubleValue - mean
            return $0 + difference * difference
        }
        return NSNumber(value: sqrt(squares / Double(numbers.count)))
    default: preconditionFailure("Unknown predicate aggregate")
    }
}
