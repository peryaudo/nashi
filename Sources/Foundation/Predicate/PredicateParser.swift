// SPDX-License-Identifier: Apache-2.0
// Predicate format grammar. See docs/spec/Foundation/NSPredicate.md [G-syn], [G-bnf] and F1–F7.

import ObjectiveC

private enum PredicateToken {
    case word(String)
    case symbol(String)
    case value(Any?)
    case keyPath(String)
    case end

    var spelling: String? {
        switch self {
        case let .word(word): word.uppercased()
        case let .symbol(symbol): symbol
        default: nil
        }
    }
}

private struct PredicateLexer {
    let input: [Character]
    var offset = 0
    var argument = 0
    var arguments: [Any]
    var variadic: VariadicArguments?

    var current: Character? { offset < input.count ? input[offset] : nil }

    mutating func take(while matches: (Character) -> Bool) -> String {
        let start = offset
        while let next = current, matches(next) { offset += 1 }
        return String(input[start..<offset])
    }

    mutating func tokens() -> [PredicateToken] {
        var result: [PredicateToken] = []
        while let character = current {
            offset += 1
            switch character {
            case _ where character.isWhitespace: continue
            case "'", "\"": result.append(.value(quoted(character)))
            case "%": result.append(placeholder())
            case _ where character.isASCII && character.isNumber:
                offset -= 1
                result.append(.value(number()))
            case _ where character.isLetter || "_@#".contains(character):
                let word = String(character) + take { $0.isLetter || $0.isNumber || $0 == "_" }
                if word.uppercased() == "UTI", current == "-" {
                    result.append(.word(word + take { $0.isLetter || $0 == "-" }))
                } else {
                    result.append(.word(word))
                }
            default:
                let pair = String(character) + (current.map(String.init) ?? "")
                if ["==", "!=", "<>", "<=", "=<", ">=", "=>", "&&", "||", "**", ":="].contains(pair) {
                    offset += 1
                    result.append(.symbol(pair))
                } else {
                    result.append(.symbol(String(character)))
                }
            }
        }
        return result + [.end]
    }

    mutating func quoted(_ delimiter: Character) -> String {
        var result = ""
        while let character = current {
            offset += 1
            if character == delimiter { return result }
            guard character == "\\", let escaped = current else {
                result.append(character)
                continue
            }
            offset += 1
            switch escaped {
            case "n": result.append("\n")
            case "t": result.append("\t")
            case "r": result.append("\r")
            case "\\", "'", "\"": result.append(escaped)
            case "x", "u", "0"..."7":
                let radix = escaped == "x" || escaped == "u" ? 16 : 8
                let limit = escaped == "u" ? 4 : 2
                var digits = radix == 8 ? String(escaped) : ""
                for _ in 0..<limit {
                    guard let next = current, Int(String(next), radix: radix) != nil else { break }
                    offset += 1
                    digits.append(next)
                }
                guard let value = UInt32(digits, radix: radix), let scalar = UnicodeScalar(value) else {
                    preconditionFailure("Invalid predicate string escape")
                }
                result.unicodeScalars.append(scalar)
            default: result.append(contentsOf: ["\\", escaped])
            }
        }
        preconditionFailure("Unterminated predicate string")
    }

    mutating func number() -> NSNumber {
        let start = offset
        let digits = take { $0.isASCII && $0.isNumber }
        if digits == "0", let prefix = current, "xXoObB".contains(prefix) {
            offset += 1
            let hex = prefix == "x" || prefix == "X"
            let suffix = take { $0.isASCII && ($0.isNumber || $0.isLetter) }
            if hex, let value = UInt64(suffix, radix: 16) { return predicateInteger(value) }
            return NSNumber(value: Int32(0))
        }
        if current == "." {
            offset += 1
            _ = take { $0.isASCII && $0.isNumber }
        }
        if current == "e" || current == "E" {
            offset += 1
            if current == "-" || current == "+" { offset += 1 }
            precondition(!take { $0.isASCII && $0.isNumber }.isEmpty, "Invalid predicate exponent")
        }
        if String(input[start..<offset]) == digits, let value = UInt64(digits) {
            return predicateInteger(value)
        }
        guard let value = Double(String(input[start..<offset])) else {
            preconditionFailure("Invalid predicate number")
        }
        return NSNumber(value: value)
    }

    mutating func placeholder() -> PredicateToken {
        guard var kind = current else { preconditionFailure("Incomplete predicate placeholder") }
        offset += 1
        if kind == "%" { return .value("%") }
        let long = kind == "l" || kind == "q"
        if long {
            if current == "l" { offset += 1 }
            guard let next = current else { preconditionFailure("Incomplete predicate placeholder") }
            kind = next
            offset += 1
        }
        let floating = "fFeEgG".contains(kind)
        let value: Any?
        if variadic != nil {
            let word = variadic!.next(floating: floating)
            if kind == "@" || kind == "K" {
                value = UnsafeRawPointer(bitPattern: word).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
            } else if floating {
                value = NSNumber(value: Double(bitPattern: UInt64(bitPattern: Int64(word))))
            } else {
                value = NSNumber(value: word)
            }
        } else {
            precondition(argument < arguments.count, "Missing predicate argument")
            value = arguments[argument]
            argument += 1
        }
        if kind == "K" {
            guard let key = value as? String else { preconditionFailure("%K requires a key path string") }
            return .keyPath(key)
        }
        if kind == "@" || floating { return .value(value) }
        guard let number = value as? NSNumber else { preconditionFailure("Expected a numeric predicate argument") }
        if "di".contains(kind) {
            return .value(long ? NSNumber(value: number.int64Value) : NSNumber(value: number.int32Value))
        }
        if "uoxX".contains(kind) {
            return .value(long ? NSNumber(value: number.uint64Value) : NSNumber(value: number.uint32Value))
        }
        preconditionFailure("Unsupported predicate placeholder")
    }
}

private func predicateInteger(_ value: UInt64) -> NSNumber {
    if let narrow = Int32(exactly: value) { return NSNumber(value: narrow) }
    if let signed = Int64(exactly: value) { return NSNumber(value: signed) }
    return NSNumber(value: value)
}

internal final class PredicateParser {
    private let tokens: [PredicateToken]
    private let closingParentheses: [Int: Int]
    private var offset = 0
    private var current: PredicateToken { tokens[offset] }

    init(_ format: String, _ arguments: [Any]) {
        var lexer = PredicateLexer(input: Array(format), arguments: arguments)
        let tokens = lexer.tokens()
        self.tokens = tokens
        closingParentheses = Self.matchingParentheses(tokens)
    }

    init(_ format: String, _ arguments: CVaListPointer) {
        var lexer = PredicateLexer(input: Array(format), arguments: [], variadic: VariadicArguments(arguments))
        let tokens = lexer.tokens()
        self.tokens = tokens
        closingParentheses = Self.matchingParentheses(tokens)
    }

    private static func matchingParentheses(_ tokens: [PredicateToken]) -> [Int: Int] {
        var opens: [Int] = []
        var closes: [Int: Int] = [:]
        for (index, token) in tokens.enumerated() {
            switch token.spelling {
            case "(": opens.append(index)
            case ")":
                if let open = opens.popLast() { closes[open] = index }
            default: break
            }
        }
        return closes
    }

    private func isPredicateGroup() -> Bool {
        guard current.spelling == "(", let close = closingParentheses[offset] else { return false }
        guard let next = tokens[close + 1].spelling else { return true }
        return Self.operators[next] == nil && Self.arithmetic[next] == nil
            && next != "." && next != "[" && next != "UTI-EQUALS" && next != "UTI-CONFORMS-TO"
    }

    func parsePredicate() -> PredicateBody {
        guard let body = logicalOr(), case .end = current else { preconditionFailure("Invalid predicate format") }
        return body
    }

    func parseExpression() -> NSExpression {
        guard let expression = expression(), case .end = current else { preconditionFailure("Invalid expression format") }
        return expression
    }

    private func consume(_ spellings: String...) -> Bool {
        guard let spelling = current.spelling, spellings.contains(spelling) else { return false }
        offset += 1
        return true
    }

    private func logicalOr() -> PredicateBody? {
        guard let first = logicalAnd() else { return nil }
        if !consume("OR", "||") { return first }
        var children = [NSPredicate.concrete(first)]
        repeat {
            guard let child = logicalAnd() else { return nil }
            children.append(NSPredicate.concrete(child))
        } while consume("OR", "||")
        return .compound(.or, children)
    }

    private func logicalAnd() -> PredicateBody? {
        guard let first = comparison() else { return nil }
        if !consume("AND", "&&") { return first }
        var children = [NSPredicate.concrete(first)]
        repeat {
            guard let child = comparison() else { return nil }
            children.append(NSPredicate.concrete(child))
        } while consume("AND", "&&")
        return .compound(.and, children)
    }

    private func negated(_ body: PredicateBody) -> PredicateBody {
        if case let .compound(.not, children) = body, children.count == 1 { return children[0].body }
        return .compound(.not, [NSPredicate.concrete(body)])
    }

    private func comparison() -> PredicateBody? {
        if consume("NOT", "!") { return comparison().map(negated) }
        if consume("TRUEPREDICATE") { return .value(true) }
        if consume("FALSEPREDICATE") { return .value(false) }
        if isPredicateGroup() {
            offset += 1
            guard let grouped = logicalOr(), consume(")") else { return nil }
            return grouped
        }
        let none = consume("NONE")
        let modifier: NSComparisonPredicate.Modifier = none || consume("ANY", "SOME") ? .any : consume("ALL") ? .all : .direct
        guard let left = expression(), let spelling = current.spelling else { return nil }
        if consume("UTI-EQUALS", "UTI-CONFORMS-TO") {
            guard modifier == .direct, let right = expression() else { return nil }
            return .uti(left, right, conforms: spelling == "UTI-CONFORMS-TO")
        }
        guard let op = Self.operators[spelling] else { return nil }
        offset += 1
        var options: NSComparisonPredicate.Options = []
        if consume("[") {
            guard op != .between, case let .word(letters) = current else { return nil }
            offset += 1
            guard consume("]") else { return nil }
            for letter in letters.lowercased() {
                switch letter {
                case "c": options.insert(.caseInsensitive)
                case "d": options.insert(.diacriticInsensitive)
                case "n": options.insert(.normalized)
                default: break
                }
            }
        }
        guard let right = expression() else { return nil }
        let body: PredicateBody = .comparison(left, right, modifier, op, options, nil)
        return none ? negated(body) : body
    }

    private static let operators: [String: NSComparisonPredicate.Operator] = [
        "=": .equalTo, "==": .equalTo, "!=": .notEqualTo, "<>": .notEqualTo,
        "<": .lessThan, "<=": .lessThanOrEqualTo, "=<": .lessThanOrEqualTo,
        ">": .greaterThan, ">=": .greaterThanOrEqualTo, "=>": .greaterThanOrEqualTo,
        "MATCHES": .matches, "LIKE": .like, "BEGINSWITH": .beginsWith, "ENDSWITH": .endsWith,
        "IN": .in, "CONTAINS": .contains, "BETWEEN": .between
    ]

    private static let arithmetic = Dictionary(uniqueKeysWithValues: predicateArithmetic.map { ($0.value.0, ($0.key, $0.value.1)) })

    private func expression(minimumPrecedence: Int = 0) -> NSExpression? {
        guard var left = primary() else { return nil }
        while true {
            if consume(".") {
                guard case let .word(word) = current else { return nil }
                offset += 1
                let name = word.uppercased() == "SELF" ? "SELF" : word
                switch left.body {
                case .evaluatedObject: left = NSExpression(forKeyPath: name)
                case let .path(base, prefix): left = NSExpression(body: .path(base, prefix + "." + name))
                default: left = NSExpression(body: .path(left, name))
                }
                continue
            }
            if consume("[") {
                var special = ""
                var index: NSExpression?
                if let word = current.spelling, ["FIRST", "LAST", "SIZE"].contains(word) {
                    special = word
                    offset += 1
                } else {
                    guard let parsed = expression() else { return nil }
                    index = parsed
                }
                guard consume("]") else { return nil }
                left = NSExpression(body: .index(left, index, special))
                continue
            }
            guard let key = current.spelling, let (name, precedence) = Self.arithmetic[key],
                  precedence >= minimumPrecedence else { return left }
            offset += 1
            guard let right = expression(minimumPrecedence: precedence + (key == "**" ? 0 : 1)) else { return nil }
            left = NSExpression(body: .function(name, nil, [left, right]))
        }
    }

    private func primary() -> NSExpression? {
        if consume("(") {
            guard let value = expression(), consume(")") else { return nil }
            return value
        }
        if consume("{") {
            return expressionList(ending: "}").map { NSExpression(forAggregate: $0) }
        }
        if consume("-") {
            if case let .value(number as NSNumber) = current {
                offset += 1
                if let magnitude = Int64(number.stringValue), magnitude >= 0 {
                    return NSExpression(forConstantValue: NSNumber(value: -magnitude))
                }
                return NSExpression(forConstantValue: NSNumber(value: -number.doubleValue))
            }
            guard let rhs = expression(minimumPrecedence: 4) else { return nil }
            return NSExpression(body: .function("from:subtract:", nil, [NSExpression(forConstantValue: 0), rhs]))
        }
        if consume("$") {
            guard case let .word(name) = current else { return nil }
            offset += 1
            if consume(":=") {
                return expression().map { NSExpression(body: .assignment(name, $0)) }
            }
            return NSExpression(forVariable: name)
        }
        switch current {
        case let .value(value):
            offset += 1
            return NSExpression(forConstantValue: value)
        case let .keyPath(name):
            offset += 1
            return NSExpression(forKeyPath: name)
        case let .word(word):
            offset += 1
            switch word.uppercased() {
            case "NIL", "NULL": return NSExpression(forConstantValue: nil)
            case "YES", "TRUE": return NSExpression(forConstantValue: NSNumber(value: true))
            case "NO", "FALSE": return NSExpression(forConstantValue: NSNumber(value: false))
            case "SELF": return .expressionForEvaluatedObject()
            case "ANYKEY": return .expressionForAnyKey()
            default:
                if consume("(") { return function(word) }
                return NSExpression(forKeyPath: word)
            }
        default: return nil
        }
    }

    private func expressionList(ending: String) -> [NSExpression]? {
        if consume(ending) { return [] }
        var arguments: [NSExpression] = []
        repeat {
            guard let value = expression() else { return nil }
            arguments.append(value)
        } while consume(",")
        return consume(ending) ? arguments : nil
    }

    private func function(_ spelling: String) -> NSExpression? {
        switch spelling.uppercased() {
        case "SUBQUERY":
            guard let source = expression(), consume(","), consume("$"), case let .word(name) = current else { return nil }
            offset += 1
            guard consume(","), let body = logicalOr(), consume(")") else { return nil }
            return NSExpression(forSubquery: source, usingIteratorVariable: name, predicate: NSPredicate.concrete(body))
        case "TERNARY":
            guard let body = logicalOr(), consume(","), let yes = expression(), consume(","),
                  let no = expression(), consume(")") else { return nil }
            return NSExpression(forConditional: NSPredicate.concrete(body), trueExpression: yes, falseExpression: no)
        case "FUNCTION":
            guard let args = expressionList(ending: ")"), args.count >= 2,
                  case let .constant(name as String) = args[1].body else { return nil }
            return NSExpression(body: .function(name, args[0], Array(args.dropFirst(2))))
        case "CAST":
            guard let args = expressionList(ending: ")"), args.count == 2 else { return nil }
            if case let .constant(value) = args[0].body,
               case let .constant(name as String) = args[1].body {
                switch (name, value) {
                case ("NSDate", is String), ("NSString", is NSNumber),
                     ("NSNumber", is NSNumber), ("NSDecimalNumber", is NSNumber):
                    return NSExpression(forConstantValue: predicateCast(value, to: name))
                default:
                    break
                }
            }
            return NSExpression(body: .function("cast:to:", nil, args))
        default:
            guard let args = expressionList(ending: ")"),
                  let name = predicateFunctions.keys.first(where: {
                      $0.split(separator: ":").first?.lowercased() == spelling.lowercased()
                          && predicateFunctions[$0] == args.count
                  }) else { return nil }
            return NSExpression(body: .function(name, nil, args))
        }
    }
}
