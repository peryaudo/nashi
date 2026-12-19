// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

private enum FoundationFuzzInput {
    static func refuse(_ reason: String) -> Never {
        fatalError("NashiFuzz: unusable input: \(reason)")
    }

    static func read<T: Decodable>(_ type: T.Type) -> T {
        guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"] else {
            refuse("NASHI_PROBE_INPUT is missing")
        }
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: path)
            guard attributes[.type] as? FileAttributeType == .typeRegular else {
                refuse("NASHI_PROBE_INPUT must name a regular file")
            }
            return try JSONDecoder().decode(type, from: Data(contentsOf: URL(fileURLWithPath: path)))
        } catch {
            refuse("cannot read or decode NASHI_PROBE_INPUT: \(error)")
        }
    }
}

private struct FoundationFuzzBatch: Decodable {
    struct Case: Decodable {
        let id: String
        let ops: [FoundationFuzzOperation]
        let operationInventory: Bool?
    }

    let fuzz: Int
    let module: String
    let cases: [Case]
}

private struct KeyValueEdit: Decodable {
    enum Kind: String, Decodable {
        case add, insert, replace, remove
        case setPath, setLeaf, replaceLeaf, detached, first, last
    }
    let kind: Kind
    let index: Int?
    let text: String?
}

private struct FoundationFuzzOperation: Decodable {
    enum Name: String, Decodable, CaseIterable {
        case arrayAdd, arrayRemove, arrayFind, arrayGet
        case dictSet, dictRemove, dictGet
        case stringSet, stringAppend, stringFind, stringUnit
        case kvcSet, kvcGet, observe, unobserve
        case kvcPath, kvcOperators, kvcUndefined, kvcNilScalar
        case kvoPath, kvoDependent, kvoArrayProxy, kvoSetProxy
        case arrayRange, arrayReplace, arrayEnumerate, arraySort, arrayCopy
        case dictionaryReplace, dictionaryEnumerate, dictionarySort, dictionaryCopy
        case setReplace, setEnumerate, setCopy
        case orderedRange, orderedReplace, orderedEnumerate, orderedSort, orderedCopy
        case indexRange, indexReplace, indexEnumerate, indexCopy
        case stringRange, stringReplace, stringCompare, stringCase, stringComponents, stringEnumerate
        case numberConvert, numberCompare, decimalConvert, decimalCompare, decimalArithmetic
        case predicateEvaluate, descriptorSort, archiveRoundTrip, notificationPost, errorInfo, bridgeRoundTrip, progressTree
        case jsonRoundTrip, plistRoundTrip, numberFormat, dateFormat, byteCountFormat, durationFormat
        case dateValue, dateComponents, calendarValue, urlValue, urlComponents, dataValue, uuidValue, indexPathValue, measurementValue

        var usesValueInput: Bool {
            switch self {
            case .numberFormat, .dateFormat, .byteCountFormat, .durationFormat, .dateValue,
                 .dateComponents, .calendarValue, .urlValue, .urlComponents, .dataValue,
                 .uuidValue, .indexPathValue, .measurementValue: return true
            default: return false
            }
        }
    }

    let op: Name
    let text: String?
    let index: Int?
    let id: Int?
    let key: String?
    let initial: Bool?
    let prior: Bool?
    let items: [FuzzValue]?
    let offset: Int?
    let length: Int?
    let operand: String?
    let option: Int?
    let edits: [KeyValueEdit]?
    let number: Int?
    let valueExperiment: ValueExperiment?

    private enum CodingKeys: CodingKey {
        case op, text, index, id, key, initial, prior, items, offset, length, operand, option, edits, number
    }

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        op = try fields.decode(Name.self, forKey: .op)
        switch op {
        case .arrayAdd, .arrayRemove, .arrayFind, .dictSet, .stringSet, .stringAppend, .stringFind:
            text = try fields.decode(String.self, forKey: .text)
        case .stringRange, .stringReplace, .stringCompare, .stringCase, .stringComponents, .stringEnumerate, .decimalConvert, .decimalCompare, .decimalArithmetic:
            text = try fields.decode(String.self, forKey: .text)
        case .kvcPath, .kvcOperators, .kvcUndefined, .errorInfo, .bridgeRoundTrip:
            text = try fields.decode(String.self, forKey: .text)
        case .kvcSet:
            text = try fields.decode(String?.self, forKey: .text)
        default:
            text = nil
        }
        switch op {
        case .dictSet, .dictRemove, .dictGet, .kvcSet, .kvcGet, .observe, .unobserve:
            let key = try fields.decode(String.self, forKey: .key)
            guard key == "label" || key == "other" else {
                FoundationFuzzInput.refuse("unknown key \(key)")
            }
            self.key = key
        default:
            key = nil
        }
        switch op {
        case .observe, .unobserve:
            let id = try fields.decode(Int.self, forKey: .id)
            guard (0...1).contains(id) else {
                FoundationFuzzInput.refuse("observer id must be 0 or 1")
            }
            self.id = id
        default:
            id = nil
        }
        if op == .observe || [.kvoPath, .kvoDependent, .kvoArrayProxy, .kvoSetProxy].contains(op) {
            initial = try fields.decode(Bool.self, forKey: .initial)
            prior = try fields.decode(Bool.self, forKey: .prior)
        } else {
            initial = nil
            prior = nil
        }
        if [.kvoPath, .kvoDependent, .kvoArrayProxy, .kvoSetProxy].contains(op) {
            let decoded = try fields.decode([KeyValueEdit].self, forKey: .edits)
            guard (1...8).contains(decoded.count) else {
                FoundationFuzzInput.refuse("key-value edits must contain 1 through 8 entries")
            }
            var arrayCount = 2
            var hasDetachedLeaf = false
            for edit in decoded {
                switch (op, edit.kind) {
                case (.kvoArrayProxy, .add):
                    guard edit.text != nil, edit.index == nil else { FoundationFuzzInput.refuse("invalid array add") }
                    arrayCount += 1
                case (.kvoArrayProxy, .insert):
                    guard let index = edit.index, (0...arrayCount).contains(index), edit.text != nil else {
                        FoundationFuzzInput.refuse("invalid array insertion")
                    }
                    arrayCount += 1
                case (.kvoArrayProxy, .replace):
                    guard let index = edit.index, (0..<arrayCount).contains(index), edit.text != nil else {
                        FoundationFuzzInput.refuse("invalid array replacement")
                    }
                case (.kvoArrayProxy, .remove):
                    guard let index = edit.index, (0..<arrayCount).contains(index), edit.text == nil else {
                        FoundationFuzzInput.refuse("invalid array removal")
                    }
                    arrayCount -= 1
                case (.kvoPath, .replaceLeaf):
                    guard edit.text != nil, edit.index == nil else { FoundationFuzzInput.refuse("invalid leaf replacement") }
                    hasDetachedLeaf = true
                case (.kvoPath, .detached):
                    guard hasDetachedLeaf, edit.text != nil, edit.index == nil else {
                        FoundationFuzzInput.refuse("detached edit requires a replaced leaf")
                    }
                case (.kvoPath, .setPath), (.kvoPath, .setLeaf), (.kvoDependent, .first), (.kvoDependent, .last),
                     (.kvoSetProxy, .add), (.kvoSetProxy, .remove):
                    guard edit.text != nil, edit.index == nil else { FoundationFuzzInput.refuse("invalid key-value edit") }
                default:
                    FoundationFuzzInput.refuse("edit kind is not valid for this operation")
                }
            }
            edits = decoded
        } else {
            edits = nil
        }
        if op == .kvcNilScalar || op == .errorInfo || op == .predicateEvaluate {
            let initialNumber = try fields.decode(Int.self, forKey: .number)
            guard (-1_000_000...1_000_000).contains(initialNumber) else {
                FoundationFuzzInput.refuse("number is outside the bounded domain")
            }
            number = initialNumber
        } else {
            number = nil
        }
        switch op {
        case .arrayRange, .arrayReplace, .arrayEnumerate, .arraySort, .arrayCopy,
             .dictionaryReplace, .dictionaryEnumerate, .dictionarySort, .dictionaryCopy,
             .setReplace, .setEnumerate, .setCopy,
             .orderedRange, .orderedReplace, .orderedEnumerate, .orderedSort, .orderedCopy,
             .numberConvert, .numberCompare, .kvcOperators, .predicateEvaluate, .descriptorSort,
             .archiveRoundTrip, .notificationPost, .errorInfo, .bridgeRoundTrip, .progressTree, .jsonRoundTrip, .plistRoundTrip:
            let decoded = try fields.decode([FuzzValue].self, forKey: .items)
            guard (2...16).contains(decoded.count) else {
                FoundationFuzzInput.refuse("items must contain 2 through 16 values")
            }
            if [.numberConvert, .numberCompare, .kvcOperators, .predicateEvaluate, .descriptorSort].contains(op) {
                guard decoded.allSatisfy({ $0.object is NSNumber }) else {
                    FoundationFuzzInput.refuse("number operations require numbers")
                }
            }
            if op == .progressTree {
                guard decoded.allSatisfy({ value in
                    if case .integer(let count) = value { return [2, 4, 8, 16].contains(count) }
                    return false
                }) else { FoundationFuzzInput.refuse("progress child totals must be 2, 4, 8 or 16") }
            }
            if op == .plistRoundTrip && decoded.contains(where: \.containsNull) {
                FoundationFuzzInput.refuse("property lists cannot contain null")
            }
            items = decoded
        default:
            items = nil
        }
        switch op {
        case .arrayRange, .arrayReplace, .orderedRange, .orderedReplace,
             .indexRange, .indexReplace, .indexEnumerate, .indexCopy, .stringRange, .stringReplace:
            let start = try fields.decode(Int.self, forKey: .offset)
            let count = try fields.decode(Int.self, forKey: .length)
            guard (0...16).contains(start), (0...16).contains(count) else {
                FoundationFuzzInput.refuse("range fields must be in 0...16")
            }
            offset = start
            length = count
        default:
            offset = nil
            length = nil
        }
        switch op {
        case .orderedReplace, .stringReplace, .stringCompare, .stringComponents, .decimalCompare, .decimalArithmetic:
            operand = try fields.decode(String.self, forKey: .operand)
        default:
            operand = nil
        }
        if [.stringCompare, .predicateEvaluate, .descriptorSort, .jsonRoundTrip, .plistRoundTrip].contains(op) {
            let selected = try fields.decode(Int.self, forKey: .option)
            guard (0...([.stringCompare, .predicateEvaluate].contains(op) ? 2 : 1)).contains(selected) else { FoundationFuzzInput.refuse("invalid operation option") }
            option = selected
        } else {
            option = nil
        }
        if op == .decimalConvert || op == .decimalCompare || op == .decimalArithmetic {
            for input in [text, operand].compactMap({ $0 }) {
                let digits = input.first == "-" ? input.dropFirst() : input[...]
                guard (1...14).contains(digits.count),
                      digits.contains(where: { $0.isASCII && $0.isNumber }),
                      digits.allSatisfy({ $0 == "." || ($0.isASCII && $0.isNumber) }),
                      digits.filter({ $0 == "." }).count <= 1,
                      let decimal = Decimal(string: input), !decimal.isNaN else {
                    FoundationFuzzInput.refuse("decimal must be a bounded base-10 literal")
                }
            }
            if op == .decimalArithmetic && Decimal(string: operand!) == 0 {
                FoundationFuzzInput.refuse("decimal division requires a nonzero operand")
            }
        }
        valueExperiment = op.usesValueInput ? try ValueExperiment(op, from: decoder) : nil
        index = (op == .arrayGet || op == .stringUnit) ? try fields.decode(Int.self, forKey: .index) : nil
    }
}

// Each independent experiment decodes only the fields it actually uses.
private enum ValueExperiment {
    case numberFormat(Int, digits: Int, percent: Bool)
    case dateFormat(Int, isoSeparator: Bool)
    case byteCountFormat(Int, binary: Bool)
    case durationFormat(Int, abbreviated: Bool)
    case dateValue(Int, amount: Int)
    case dateComponents([Int])
    case calendarValue(Int, component: Calendar.Component, amount: Int)
    case urlValue(String, parent: Bool)
    case urlComponents(String, query: String, http: Bool)
    case dataValue([UInt8], append: UInt8)
    case uuidValue(String)
    case indexPathValue([Int], append: Int)
    case measurementValue(Int, source: UnitLength, destination: UnitLength)

    private enum Key: CodingKey {
        case number, option, digits, amount, fields, text, operand, unit
    }

    init(_ op: FoundationFuzzOperation.Name, from decoder: Decoder) throws {
        let input = try decoder.container(keyedBy: Key.self)
        func integer(_ key: Key, _ range: ClosedRange<Int>) throws -> Int {
            let number = try input.decode(Int.self, forKey: key)
            guard range.contains(number) else { FoundationFuzzInput.refuse("value experiment integer outside bounded domain") }
            return number
        }
        func style() throws -> Bool { try integer(.option, 0...1) == 1 }
        func text(_ key: Key) throws -> String {
            let value = try input.decode(String.self, forKey: key)
            guard value.utf8.count <= 128, !value.unicodeScalars.contains(where: { $0.value < 32 || $0.value == 127 }) else {
                FoundationFuzzInput.refuse("invalid URL or UUID text")
            }
            return value
        }
        func list(_ count: ClosedRange<Int>, _ range: ClosedRange<Int>) throws -> [Int] {
            let values = try input.decode([Int].self, forKey: .fields)
            guard count.contains(values.count), values.allSatisfy(range.contains) else {
                FoundationFuzzInput.refuse("invalid value experiment list")
            }
            return values
        }
        let signed = -1_000_000...1_000_000
        let dates = -315_360_000...315_360_000
        switch op {
        case .numberFormat:
            self = try .numberFormat(integer(.number, signed), digits: integer(.digits, 0...3), percent: style())
        case .dateFormat:
            self = try .dateFormat(integer(.number, dates), isoSeparator: style())
        case .byteCountFormat:
            self = try .byteCountFormat(integer(.number, signed), binary: style())
        case .durationFormat:
            self = try .durationFormat(integer(.number, signed), abbreviated: style())
        case .dateValue:
            self = try .dateValue(integer(.number, dates), amount: integer(.amount, signed))
        case .dateComponents:
            let values = try list(5...5, 0...2010)
            guard (1990...2010).contains(values[0]), (1...12).contains(values[1]),
                  (1...31).contains(values[2]), (0...23).contains(values[3]), (0...59).contains(values[4]) else {
                FoundationFuzzInput.refuse("invalid civil date fields")
            }
            self = .dateComponents(values)
        case .calendarValue:
            let components: [Calendar.Component] = [.hour, .day, .month, .year]
            self = try .calendarValue(integer(.number, dates), component: components[integer(.option, 0...3)], amount: integer(.amount, -48...48))
        case .urlValue:
            let path = try text(.text)
            let allowed = Set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_~")
            guard path.split(separator: "/", omittingEmptySubsequences: false).allSatisfy({ !$0.isEmpty && $0.allSatisfy(allowed.contains) }) else {
                FoundationFuzzInput.refuse("relative URL path must have nonempty unreserved segments")
            }
            self = try .urlValue(path, parent: style())
        case .urlComponents:
            let path = try text(.text)
            guard path.hasPrefix("/") else { FoundationFuzzInput.refuse("URL path must start with a slash") }
            self = try .urlComponents(path, query: text(.operand), http: style())
        case .dataValue:
            self = try .dataValue(list(0...32, 0...255).map(UInt8.init), append: UInt8(integer(.number, 0...255)))
        case .uuidValue:
            let string = try text(.text)
            let bytes = Array(string.utf8)
            let separators = [8, 13, 18, 23]
            guard bytes.count == 36, bytes.enumerated().allSatisfy({ index, byte in
                if separators.contains(index) { return byte == 45 }
                return (48...57).contains(byte) || (65...70).contains(byte) || (97...102).contains(byte)
            }) else { FoundationFuzzInput.refuse("invalid UUID text") }
            self = .uuidValue(string)
        case .indexPathValue:
            self = try .indexPathValue(list(0...8, 0...1_000_000), append: integer(.number, 0...1_000_000))
        case .measurementValue:
            let units: [UnitLength] = [.meters, .centimeters, .kilometers]
            self = try .measurementValue(integer(.number, signed), source: units[integer(.option, 0...2)], destination: units[integer(.unit, 0...2)])
        default:
            FoundationFuzzInput.refuse("not a value experiment")
        }
    }
}

// Materialize JSON values as Foundation objects, including nested collections.
private indirect enum FuzzValue: Decodable {
    case null, string(String), integer(Int), real(Double), array([FuzzValue]), dictionary([String: FuzzValue])

    init(from decoder: Decoder) throws {
        let field = try decoder.singleValueContainer()
        if field.decodeNil() { self = .null }
        else if let value = try? field.decode(String.self) { self = .string(value) }
        else if let value = try? field.decode(Int.self), (-1_000_000...1_000_000).contains(value) {
            self = .integer(value)
        }
        else if let value = try? field.decode(Double.self), (-1_000_000...1_000_000).contains(value) {
            self = .real(value)
        }
        else if let value = try? field.decode([FuzzValue].self) { self = .array(value) }
        else if let value = try? field.decode([String: FuzzValue].self) { self = .dictionary(value) }
        else { FoundationFuzzInput.refuse("invalid collection value") }
    }

    var containsNull: Bool {
        switch self {
        case .null: return true
        case .array(let values): return values.contains(where: \.containsNull)
        case .dictionary(let values): return values.values.contains(where: \.containsNull)
        default: return false
        }
    }

    var object: NSObject {
        switch self {
        case .null: return NSNull()
        case .string(let value): return value as NSString
        case .integer(let value): return NSNumber(value: value)
        case .real(let value): return NSNumber(value: value)
        case .array(let values): return NSArray(array: values.map(\.object))
        case .dictionary(let values): return NSDictionary(dictionary: values.mapValues(\.object))
        }
    }
}

// Canonical, type-tagged records preserve order in arrays and remove incidental
// enumeration order in dictionaries and sets. Numeric hash values can vary
// between processes, so record the equal-objects hash invariant instead.
private func token(_ object: Any) -> String {
    if object is NSNull { return "null" }
    if let value = object as? NSNumber { return "number:" + value.stringValue }
    if let value = object as? NSString { return "string:" + String(value.length) + ":" + (value as String) }
    if let value = object as? NSArray {
        return "array:[" + (0..<value.count).map { token(value.object(at: $0)) }.joined(separator: ",") + "]"
    }
    if let value = object as? NSDictionary {
        return "dictionary:{" + value.allKeys.map { key in
            token(key) + "=" + token(value.object(forKey: key)!)
        }.sorted().joined(separator: ",") + "}"
    }
    FoundationFuzzInput.refuse("unexpected Foundation value in collection")
}

private func compareTokens(_ lhs: Any, _ rhs: Any) -> ComparisonResult {
    let a = Array(token(lhs).utf8), b = Array(token(rhs).utf8)
    if a == b { return .orderedSame }
    return a.lexicographicallyPrecedes(b) ? .orderedAscending : .orderedDescending
}

private func copyRecord(_ object: NSObject, _ copy: NSObject, _ mutable: NSObject) -> [Bool] {
    [object.isEqual(copy), object.isEqual(mutable), copy.isEqual(mutable),
     object.hash == copy.hash, object.hash == mutable.hash]
}

private func boundedRange(_ step: FoundationFuzzOperation, _ count: Int) -> NSRange {
    let start = min(step.offset!, count)
    return NSRange(location: start, length: min(step.length!, count - start))
}

// Direct notification callbacks run on the posting thread (nil queue).
private final class NotificationTrace: @unchecked Sendable {
    var entries: [[String: Any]] = []
}

private func interpretSerialization(_ step: FoundationFuzzOperation) -> Any {
    let graph = NSArray(array: step.items!.map(\.object))
    do {
        let decoded: Any
        let data: Data
        if step.op == .jsonRoundTrip {
            guard JSONSerialization.isValidJSONObject(graph) else { return ["valid": false] }
            data = try JSONSerialization.data(withJSONObject: graph, options: step.option == 0 ? [] : [.prettyPrinted, .sortedKeys])
            decoded = try JSONSerialization.jsonObject(with: data)
        } else {
            let format: PropertyListSerialization.PropertyListFormat = step.option == 0 ? .xml : .binary
            guard PropertyListSerialization.propertyList(graph, isValidFor: format) else { return ["valid": false] }
            data = try PropertyListSerialization.data(fromPropertyList: graph, format: format, options: 0)
            decoded = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        }
        return ["original": token(graph), "decoded": token(decoded)]
    } catch {
        return ["error": (error as NSError).domain, "code": (error as NSError).code]
    }
}

private func interpretValue(_ experiment: ValueExperiment) -> Any {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(secondsFromGMT: 0)!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    calendar.firstWeekday = 1
    calendar.minimumDaysInFirstWeek = 1
    let reference = Date(timeIntervalSinceReferenceDate: 0)
    func date(_ seconds: Int) -> Date { reference.addingTimeInterval(Double(seconds)) }
    switch experiment {
    case .numberFormat(let n, let digits, let percent):
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = percent ? .percent : .decimal
        formatter.maximumFractionDigits = digits
        guard let text = formatter.string(from: NSNumber(value: Double(n) / 1000)) else { return JSONValue.null }
        return ["text": text, "parsed": formatter.number(from: text).map { $0.doubleValue as Any } ?? JSONValue.null]
    case .dateFormat(let n, let isoSeparator):
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = zone
        formatter.defaultDate = reference
        formatter.twoDigitStartDate = reference
        formatter.dateFormat = isoSeparator ? "yyyy-MM-dd'T'HH:mm:ss" : "yyyy-MM-dd HH:mm:ss"
        let text = formatter.string(from: date(n))
        return ["text": text, "parsed": formatter.date(from: text).map { $0.timeIntervalSinceReferenceDate as Any } ?? JSONValue.null]
    case .byteCountFormat(let n, let binary):
        // ByteCountFormatter has no locale setter. The runner's English environment is used.
        let formatter = ByteCountFormatter()
        formatter.countStyle = binary ? .binary : .decimal
        formatter.allowedUnits = .useAll
        formatter.allowsNonnumericFormatting = false
        return formatter.string(fromByteCount: Int64(n))
    case .durationFormat(let n, let abbreviated):
        let formatter = DateComponentsFormatter()
        formatter.calendar = calendar
        formatter.referenceDate = reference
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = abbreviated ? .abbreviated : .positional
        return formatter.string(from: Double(n)).map { $0 as Any } ?? JSONValue.null
    case .dateValue(let n, let amount):
        let original = date(n)
        let shifted = original.addingTimeInterval(Double(amount))
        return [original.timeIntervalSinceReferenceDate, shifted.timeIntervalSince(original), shifted.timeIntervalSince1970]
    case .dateComponents(let fields):
        let components = DateComponents(calendar: calendar, timeZone: zone, year: fields[0], month: fields[1],
                                        day: fields[2], hour: fields[3], minute: fields[4])
        return ["valid": components.isValidDate, "date": components.date.map { $0.timeIntervalSinceReferenceDate as Any } ?? JSONValue.null]
    case .calendarValue(let n, let component, let amount):
        guard let shifted = calendar.date(byAdding: component, value: amount, to: date(n)) else { return JSONValue.null }
        let fields = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: shifted)
        return [fields.year!, fields.month!, fields.day!, fields.hour!, fields.minute!, fields.second!]
    case .urlValue(let path, let parent):
        let base = URL(string: "https://example.com/root/")!
        guard let url = URL(string: (parent ? "../" : "") + path, relativeTo: base) else { return JSONValue.null }
        return [url.absoluteString, url.lastPathComponent, url.appendingPathExtension("txt").absoluteString]
    case .urlComponents(let path, let query, let http):
        var components = URLComponents()
        components.scheme = http ? "http" : "https"
        components.host = "example.com"
        components.path = path
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        guard let url = components.url, let decoded = URLComponents(url: url, resolvingAgainstBaseURL: true) else { return JSONValue.null }
        return [url.absoluteString, decoded.path]
    case .dataValue(let input, let append):
        let bytes = Data(input)
        let encoded = bytes.base64EncodedString()
        var edited = bytes
        edited.append(append)
        return ["base64": encoded, "decoded": Array(Data(base64Encoded: encoded)!), "edited": Array(edited)]
    case .uuidValue(let text):
        guard let uuid = UUID(uuidString: text) else { return JSONValue.null }
        return ["text": uuid.uuidString, "equal": UUID(uuidString: uuid.uuidString) == uuid]
    case .indexPathValue(let indexes, let append):
        let path = IndexPath(indexes: indexes)
        let edited = path.appending(append)
        return [Array(path), Array(edited), Array(edited.dropLast())]
    case .measurementValue(let n, let source, let destination):
        let measurement = Measurement(value: Double(n) / 1000, unit: source)
        let converted = measurement.converted(to: destination)
        return ["value": converted.value, "unit": converted.unit.symbol,
                "meters": converted.converted(to: .meters).value]
    }
}

private func interpretAdditional(_ step: FoundationFuzzOperation) -> Any {
    let items = step.items!.map(\.object)
    let array = NSArray(array: items)
    let entries = Dictionary(uniqueKeysWithValues: items.enumerated().map { ("k\($0.offset)", $0.element) })
    switch step.op {
    case .predicateEvaluate:
        let formats = ["SELF == %@", "SELF < %@", "SELF >= %@"]
        let predicate = NSPredicate(format: formats[step.option!], argumentArray: [NSNumber(value: step.number!)])
        return items.map { predicate.evaluate(with: $0) }
    case .descriptorSort:
        let descriptor = NSSortDescriptor(key: nil, ascending: step.option! == 0)
        return array.sortedArray(using: [descriptor]).map(token)
    case .archiveRoundTrip:
        let graph = NSDictionary(dictionary: ["items": array, "entries": NSDictionary(dictionary: entries)])
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: graph, requiringSecureCoding: false)
            let decoded = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data)
            guard let decoded else { FoundationFuzzInput.refuse("archive decoded nil") }
            return ["original": token(graph), "decoded": token(decoded)]
        } catch {
            return ["error": token((error as NSError).domain), "code": (error as NSError).code]
        }
    case .notificationPost:
        let center = NotificationCenter()
        let name = Notification.Name("FuzzPost")
        let other = Notification.Name("FuzzOther")
        let trace = NotificationTrace()
        let observers = (0..<2).map { id in
            center.addObserver(forName: name, object: nil, queue: nil) { notification in
                trace.entries.append(["observer": id, "name": notification.name.rawValue,
                                      "payload": token(notification.userInfo!["payload"]!)])
            }
        }
        defer { observers.forEach { center.removeObserver($0) } }
        for (index, item) in items.enumerated() {
            let postedName = index % 2 == 0 ? name : other
            trace.entries.append(["before": index])
            center.post(name: postedName, object: nil, userInfo: ["payload": item])
            trace.entries.append(["after": index])
        }
        return trace.entries
    case .errorInfo:
        let error = NSError(domain: "fuzz." + step.text!, code: step.number!,
                            userInfo: [NSLocalizedDescriptionKey: step.text!, "items": array])
        return ["domain": error.domain, "code": error.code, "description": error.localizedDescription,
                "items": token(error.userInfo["items"]!)]
    case .bridgeRoundTrip:
        let dictionary = NSDictionary(dictionary: entries)
        let swiftArray = array as! [Any]
        let swiftDictionary = dictionary as! [String: Any]
        let string = NSString(string: step.text!)
        let swiftString = string as String
        let strings = Set(items.compactMap { $0 as? String })
        let set = strings as NSSet
        let swiftSet = set as! Set<String>
        return ["array": token(swiftArray as NSArray),
                "dictionary": token(swiftDictionary as NSDictionary),
                "string": token(swiftString as NSString),
                "set": (swiftSet as NSSet).allObjects.map(token).sorted()]
    case .progressTree:
        let totals = items.map { ($0 as! NSNumber).int64Value }
        let parent = Progress.discreteProgress(totalUnitCount: Int64(totals.count))
        let children = totals.map { total -> Progress in
            let child = Progress.discreteProgress(totalUnitCount: total)
            parent.addChild(child, withPendingUnitCount: 1)
            return child
        }
        func snapshot() -> [String: Any] {
            ["completed": parent.completedUnitCount, "fraction": parent.fractionCompleted,
             "finished": parent.isFinished, "children": children.map(\.completedUnitCount)]
        }
        var records = [snapshot()]
        for child in children {
            child.completedUnitCount = child.totalUnitCount / 2
            records.append(snapshot())
        }
        for child in children.reversed() {
            child.completedUnitCount = child.totalUnitCount
            records.append(snapshot())
        }
        return records
    default:
        FoundationFuzzInput.refuse("unhandled additional operation")
    }
}

private func interpretExtended(_ step: FoundationFuzzOperation) -> Any {
    let items = step.items?.map(\.object) ?? []
    switch step.op {
    case .arrayRange, .arrayReplace, .arrayEnumerate, .arraySort, .arrayCopy:
        let array = NSArray(array: items)
        let mutable = array.mutableCopy() as! NSMutableArray
        switch step.op {
        case .arrayRange:
            return array.subarray(with: boundedRange(step, array.count)).map(token)
        case .arrayReplace:
            mutable.replaceObjects(in: boundedRange(step, mutable.count), withObjectsFrom: [items.last!])
            return (0..<mutable.count).map { token(mutable.object(at: $0)) }
        case .arrayEnumerate:
            var result: [String] = []
            array.enumerateObjects(options: .reverse) { object, index, _ in
                result.append("\(index):" + token(object))
            }
            return result
        case .arraySort:
            mutable.sort(comparator: compareTokens)
            return [array.sortedArray(comparator: compareTokens).map(token),
                    (0..<mutable.count).map { token(mutable.object(at: $0)) }]
        default:
            let copy = mutable.copy() as! NSArray
            let result = copyRecord(array, copy, mutable)
            mutable.add(NSNull())
            return ["checks": result, "copyCount": copy.count, "mutableCount": mutable.count,
                    "originalCount": array.count, "equalAfterMutation": copy.isEqual(mutable)]
        }
    case .dictionaryReplace, .dictionaryEnumerate, .dictionarySort, .dictionaryCopy:
        let entries = Dictionary(uniqueKeysWithValues: items.enumerated().map { ("k\($0.offset)", $0.element) })
        let dictionary = NSDictionary(dictionary: entries)
        let mutable = dictionary.mutableCopy() as! NSMutableDictionary
        switch step.op {
        case .dictionaryReplace:
            mutable.setObject(items.last!, forKey: "k0" as NSString)
            mutable.removeObject(forKey: "k1" as NSString)
            return token(mutable)
        case .dictionaryEnumerate:
            var result: [String] = []
            dictionary.enumerateKeysAndObjects { key, object, _ in
                result.append(token(key) + "=" + token(object))
            }
            return result.sorted()
        case .dictionarySort:
            // Values may tie. Record the ordered values, whose tie order is immaterial.
            let keys = dictionary.keysSortedByValue(comparator: compareTokens)
            return keys.map { token(dictionary.object(forKey: $0)!) }
        default:
            let copy = mutable.copy() as! NSDictionary
            let result = copyRecord(dictionary, copy, mutable)
            mutable.removeAllObjects()
            return ["checks": result, "copyCount": copy.count, "mutableCount": mutable.count,
                    "originalCount": dictionary.count, "equalAfterMutation": copy.isEqual(mutable)]
        }
    case .setReplace, .setEnumerate, .setCopy:
        let set = NSSet(array: items)
        let mutable = set.mutableCopy() as! NSMutableSet
        switch step.op {
        case .setReplace:
            mutable.remove(items[0])
            mutable.add(items[1])
            return mutable.allObjects.map(token).sorted()
        case .setEnumerate:
            var result: [String] = []
            set.enumerateObjects { object, _ in result.append(token(object)) }
            return result.sorted()
        default:
            let copy = mutable.copy() as! NSSet
            let result = copyRecord(set, copy, mutable)
            mutable.removeAllObjects()
            return ["checks": result, "copyCount": copy.count, "mutableCount": mutable.count,
                    "originalCount": set.count, "equalAfterMutation": copy.isEqual(mutable)]
        }
    case .orderedRange, .orderedReplace, .orderedEnumerate, .orderedSort, .orderedCopy:
        let set = NSOrderedSet(array: items)
        let mutable = set.mutableCopy() as! NSMutableOrderedSet
        switch step.op {
        case .orderedRange:
            let range = boundedRange(step, set.count)
            return set.objects(at: IndexSet(integersIn: range.location..<(range.location + range.length))).map(token)
        case .orderedReplace:
            let range = boundedRange(step, mutable.count)
            let replacement = step.operand! as NSString
            // Never replace an element with a different, already present member.
            if range.length > 0 && !mutable.contains(replacement) {
                mutable.replaceObject(at: range.location, with: replacement)
                mutable.removeObjects(in: NSRange(location: range.location + 1, length: range.length - 1))
            } else {
                mutable.removeObjects(in: range)
                if !mutable.contains(replacement) { mutable.insert(replacement, at: range.location) }
            }
            return mutable.array.map(token)
        case .orderedEnumerate:
            var result: [String] = []
            set.enumerateObjects(options: .reverse) { object, index, _ in
                result.append("\(index):" + token(object))
            }
            return result
        case .orderedSort:
            mutable.sort(comparator: compareTokens)
            return [set.sortedArray(comparator: compareTokens).map(token), mutable.array.map(token)]
        default:
            let copy = mutable.copy() as! NSOrderedSet
            let result = copyRecord(set, copy, mutable)
            mutable.removeAllObjects()
            return ["checks": result, "copyCount": copy.count, "mutableCount": mutable.count,
                    "originalCount": set.count, "equalAfterMutation": copy.isEqual(mutable)]
        }
    case .indexRange, .indexReplace, .indexEnumerate, .indexCopy:
        let range = NSRange(location: step.offset!, length: step.length!)
        let set = NSIndexSet(indexesIn: range)
        let mutable = set.mutableCopy() as! NSMutableIndexSet
        switch step.op {
        case .indexRange:
            return [set.contains(in: range) ? 1 : 0, set.countOfIndexes(in: range)]
        case .indexReplace:
            mutable.remove(in: NSRange(location: range.location, length: 1))
            mutable.add(in: NSRange(location: range.location + range.length, length: 2))
            var indexes: [Int] = []
            mutable.enumerate { index, _ in indexes.append(index) }
            return indexes
        case .indexEnumerate:
            mutable.add(range.location + range.length + 2)
            var ranges: [[Int]] = []
            mutable.enumerateRanges { range, _ in ranges.append([range.location, range.length]) }
            return ranges
        default:
            let copy = mutable.copy() as! NSIndexSet
            let result = copyRecord(set, copy, mutable)
            mutable.removeAllIndexes()
            return ["checks": result, "copyCount": copy.count, "mutableCount": mutable.count,
                    "originalCount": set.count, "equalAfterMutation": copy.isEqual(mutable)]
        }
    case .stringRange, .stringReplace, .stringCompare, .stringCase, .stringComponents, .stringEnumerate:
        let text = step.text!
        let string = NSString(string: text)
        switch step.op {
        case .stringRange, .stringReplace:
            // Choose ranges at composed character boundaries, avoiding split surrogates.
            let characters = Array(text)
            let range = boundedRange(step, characters.count)
            let start = String(characters.prefix(range.location)).utf16.count
            let length = String(characters.dropFirst(range.location).prefix(range.length)).utf16.count
            let utf16Range = NSRange(location: start, length: length)
            if step.op == .stringRange { return string.substring(with: utf16Range) }
            let mutable = NSMutableString(string: text)
            mutable.replaceCharacters(in: utf16Range, with: step.operand!)
            return ["immutable": string.replacingCharacters(in: utf16Range, with: step.operand!),
                    "mutable": mutable as String]
        case .stringCompare:
            let options: [NSString.CompareOptions] = [[], .caseInsensitive, .numeric]
            return string.compare(step.operand!, options: options[step.option!]).rawValue
        case .stringCase:
            return [string.lowercased, string.uppercased, string.capitalized]
        case .stringComponents:
            return string.components(separatedBy: step.operand!)
        default:
            var pieces: [String] = []
            text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .byComposedCharacterSequences) {
                substring, _, _, _ in pieces.append(substring!)
            }
            return pieces
        }
    case .numberConvert, .numberCompare:
        let first = items[0] as! NSNumber
        let second = items[1] as! NSNumber
        if step.op == .numberCompare {
            return ["order": first.compare(second).rawValue, "equal": first.isEqual(second),
                    "equalHash": !first.isEqual(second) || first.hash == second.hash]
        }
        return ["integer": String(first.int64Value), "double": first.doubleValue,
                "int8": Int(first.int8Value), "uint8": Int(first.uint8Value),
                "bool": first.boolValue, "text": first.stringValue]
    case .decimalConvert, .decimalCompare, .decimalArithmetic:
        let first = NSDecimalNumber(string: step.text!)
        if step.op == .decimalConvert {
            return ["integer": String(first.int64Value), "double": first.doubleValue, "text": first.stringValue]
        }
        let second = NSDecimalNumber(string: step.operand!)
        if step.op == .decimalCompare { return first.compare(second).rawValue }
        let before = [first.stringValue, first.decimalValue.description,
                      second.stringValue, second.decimalValue.description]
        let results = [first.adding(second), first.subtracting(second),
                       first.multiplying(by: second), first.dividing(by: second)]
        return ["values": results.map(\.stringValue),
                "decimals": results.map { $0.decimalValue.description },
                "operandsBefore": before,
                "operandsAfter": [first.stringValue, first.decimalValue.description,
                                  second.stringValue, second.decimalValue.description]]
    default:
        FoundationFuzzInput.refuse("unhandled extended operation")
    }
}

private final class FoundationFuzzModel: NSObject {
    @objc dynamic var label: String? = "a"
    @objc dynamic var other: String? = "b"
}

private final class FoundationFuzzLog {
    var entries: [[String: Any]] = []
}

private final class FoundationFuzzObserver: NSObject {
    let id: Int
    let log: FoundationFuzzLog

    init(id: Int, log: FoundationFuzzLog) {
        self.id = id
        self.log = log
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        var entry: [String: Any] = ["observer": id, "key": keyPath as Any? ?? JSONValue.null]
        for key in [NSKeyValueChangeKey.oldKey, .newKey] {
            if let value = change?[key] {
                entry[key.rawValue] = recordedKeyValue(value)
            }
        }
        if let indexes = change?[.indexesKey] as? NSIndexSet {
            var values: [Int] = []
            indexes.enumerate { index, _ in values.append(index) }
            entry["indexes"] = values
        }
        if let kind = change?[.kindKey] as? NSNumber {
            entry["kind"] = kind.intValue
        }
        if let prior = change?[.notificationIsPriorKey] as? NSNumber {
            entry["prior"] = prior.boolValue
        }
        log.entries.append(entry)
    }
}

// KVC/KVO experiments have fresh fixtures so deletion of any experiment is safe.
private final class KeyValueLeaf: NSObject {
    @objc dynamic var name: String = "a"
    @objc dynamic var items: NSArray = ["a", "b"]
    @objc dynamic var tags: NSSet = NSSet(array: ["a", "b"])
    @objc var number: Int = 5
    var hooks: [String] = []

    override func value(forUndefinedKey key: String) -> Any? {
        hooks.append("get:" + key)
        return "undefined:" + key
    }
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        hooks.append("set:" + key + ":" + (value as? String ?? "nil"))
    }
    override func setNilValueForKey(_ key: String) {
        hooks.append("nil:" + key)
        number = -1
    }
}

private final class KeyValueRoot: NSObject {
    @objc dynamic var leaf = KeyValueLeaf()
    @objc dynamic var first: String = "a"
    @objc dynamic var last: String = "b"
    @objc var combined: String { first + ":" + last }

    override class func keyPathsForValuesAffectingValue(forKey key: String) -> Set<String> {
        var result = super.keyPathsForValuesAffectingValue(forKey: key)
        if key == "combined" { result.formUnion(["first", "last"]) }
        return result
    }
}

private final class KeyValueItem: NSObject {
    @objc var name: String
    init(_ name: String) { self.name = name }
}

private func recordedKeyValue(_ value: Any?) -> Any {
    guard let value, !(value is NSNull) else { return JSONValue.null }
    if let string = value as? String { return string }
    if let number = value as? NSNumber {
        let double = number.doubleValue
        if let integer = Int(exactly: double) { return integer }
        return double
    }
    if let array = value as? NSArray {
        return (0..<array.count).map { recordedKeyValue(array.object(at: $0)) }
    }
    if let set = value as? NSSet {
        return set.allObjects.map(token).sorted()
    }
    FoundationFuzzInput.refuse("unexpected key-value result")
}

private func interpretKeyValue(_ step: FoundationFuzzOperation, _ log: FoundationFuzzLog) -> Any {
    let root = KeyValueRoot()
    let leaf = root.leaf
    switch step.op {
    case .kvcPath:
        let before = recordedKeyValue(root.value(forKeyPath: "leaf.name"))
        root.setValue(step.text!, forKeyPath: "leaf.name")
        return [before, recordedKeyValue(root.value(forKeyPath: "leaf.name"))]
    case .kvcUndefined:
        leaf.setValue(step.text!, forKey: "missing")
        let read = recordedKeyValue(leaf.value(forKey: "missing"))
        return ["read": read, "hooks": leaf.hooks]
    case .kvcNilScalar:
        leaf.number = step.number!
        let before = recordedKeyValue(leaf.value(forKey: "number"))
        leaf.setValue(nil, forKey: "number")
        return ["before": before, "number": recordedKeyValue(leaf.value(forKey: "number")), "hooks": leaf.hooks]
    case .kvcOperators:
        let numbers = NSArray(array: step.items!.map(\.object))
        var result: [String: Any] = [:]
        for path in ["@count", "@sum.self", "@avg.self", "@min.self", "@max.self"] {
            result[path] = recordedKeyValue(numbers.value(forKeyPath: path))
        }
        let a = KeyValueItem("a"), b = KeyValueItem(step.text!), c = KeyValueItem("b")
        let objects = NSArray(array: [a, b, b, c])
        let arrays = NSArray(array: [NSArray(array: [a, b]), NSArray(array: [b, c])])
        let sets = NSArray(array: [NSSet(array: [a, b]), NSSet(array: [b, c])])
        for (collection, path, unordered) in [
            (objects, "@unionOfObjects.name", false), (objects, "@distinctUnionOfObjects.name", true),
            (arrays, "@unionOfArrays.name", false), (arrays, "@distinctUnionOfArrays.name", true),
            (sets, "@unionOfSets.name", true), (sets, "@distinctUnionOfSets.name", true),
        ] {
            let values = collection.value(forKeyPath: path) as! NSArray
            let names = (0..<values.count).map { token(values.object(at: $0)) }
            result[path] = unordered ? names.sorted() : names
        }
        return result
    default:
        break
    }
    let target: NSObject
    let key: String
    switch step.op {
    case .kvoPath: target = root; key = "leaf.name"
    case .kvoDependent: target = root; key = "combined"
    case .kvoArrayProxy: target = leaf; key = "items"
    case .kvoSetProxy: target = leaf; key = "tags"
    default: FoundationFuzzInput.refuse("unexpected key-value operation")
    }
    let observer = FoundationFuzzObserver(id: 0, log: log)
    var options: NSKeyValueObservingOptions = [.old, .new]
    if step.initial! { options.insert(.initial) }
    if step.prior! { options.insert(.prior) }
    target.addObserver(observer, forKeyPath: key, options: options, context: nil)
    defer { target.removeObserver(observer, forKeyPath: key) }
    switch step.op {
    case .kvoPath:
        var detached: KeyValueLeaf?
        for edit in step.edits! {
            switch edit.kind {
            case .setPath: root.setValue(edit.text!, forKeyPath: key)
            case .setLeaf: root.leaf.name = edit.text!
            case .replaceLeaf:
                detached = root.leaf
                let replacement = KeyValueLeaf()
                replacement.name = edit.text!
                root.leaf = replacement
            case .detached: detached!.name = edit.text!
            default: FoundationFuzzInput.refuse("unexpected path edit")
            }
        }
    case .kvoDependent:
        for edit in step.edits! {
            switch edit.kind {
            case .first: root.first = edit.text!
            case .last: root.last = edit.text!
            default: FoundationFuzzInput.refuse("unexpected dependent key edit")
            }
        }
    case .kvoArrayProxy:
        let proxy = root.mutableArrayValue(forKeyPath: "leaf.items")
        for edit in step.edits! {
            switch edit.kind {
            case .add: proxy.add(edit.text!)
            case .insert: proxy.insert(edit.text!, at: edit.index!)
            case .replace: proxy.replaceObject(at: edit.index!, with: edit.text!)
            case .remove: proxy.removeObject(at: edit.index!)
            default: FoundationFuzzInput.refuse("unexpected array edit")
            }
        }
    case .kvoSetProxy:
        let proxy = root.mutableSetValue(forKeyPath: "leaf.tags")
        for edit in step.edits! {
            switch edit.kind {
            case .add: proxy.add(edit.text!)
            case .remove: proxy.remove(edit.text!)
            default: FoundationFuzzInput.refuse("unexpected set edit")
            }
        }
    default: FoundationFuzzInput.refuse("unexpected observation operation")
    }
    return recordedKeyValue(target.value(forKeyPath: key))
}

private func recordedFoundationFuzzString(_ value: Any?) -> Any {
    guard let value, !(value is NSNull) else { return JSONValue.null }
    if let text = value as? String { return text }
    return value
}

private func interpretFoundationFuzzCase(_ ops: [FoundationFuzzOperation]) -> [[String: Any]] {
    let array = NSMutableArray()
    let dict = NSMutableDictionary()
    let string = NSMutableString(string: "")
    let model = FoundationFuzzModel()
    let log = FoundationFuzzLog()
    let observers = (0...1).map { FoundationFuzzObserver(id: $0, log: log) }
    var active = [Set<String>(), Set<String>()]
    defer {
        for (id, keys) in active.enumerated() {
            for key in keys {
                model.removeObserver(observers[id], forKeyPath: key)
            }
        }
    }
    for step in ops {
        log.entries.append(["op": step.op.rawValue])
        var value: Any? = nil
        switch step.op {
        case .arrayAdd:
            array.add(step.text! as NSString)
            value = array.count
        case .arrayRemove:
            array.remove(step.text! as NSString)
            value = array.count
        case .arrayFind:
            let index = array.index(of: step.text! as NSString)
            value = index == NSNotFound ? JSONValue.null as Any : index
        case .arrayGet:
            let index = step.index!
            value = (0..<array.count).contains(index) ? recordedFoundationFuzzString(array.object(at: index)) : JSONValue.null
        case .dictSet:
            dict.setObject(step.text! as NSString, forKey: step.key! as NSString)
            value = dict.count
        case .dictRemove:
            dict.removeObject(forKey: step.key! as NSString)
            value = dict.count
        case .dictGet:
            value = recordedFoundationFuzzString(dict.object(forKey: step.key! as NSString))
        case .stringSet:
            string.setString(step.text!)
            value = string.length
        case .stringAppend:
            string.append(step.text!)
            value = string.length
        case .stringFind:
            let range = string.range(of: step.text!)
            value = range.location == NSNotFound ? JSONValue.null as Any : [range.location, range.length]
        case .stringUnit:
            let index = step.index!
            value = (0..<string.length).contains(index) ? Int(string.character(at: index)) as Any : JSONValue.null
        case .kvcSet:
            model.setValue(step.text.map { $0 as NSString }, forKey: step.key!)
        case .kvcGet:
            value = recordedFoundationFuzzString(model.value(forKey: step.key!))
        case .observe:
            let id = step.id!
            let key = step.key!
            if active[id].insert(key).inserted {
                var options: NSKeyValueObservingOptions = [.old, .new]
                if step.initial! { options.insert(.initial) }
                if step.prior! { options.insert(.prior) }
                model.addObserver(observers[id], forKeyPath: key, options: options, context: nil)
            }
        case .unobserve:
            let id = step.id!
            let key = step.key!
            if active[id].remove(key) != nil {
                model.removeObserver(observers[id], forKeyPath: key)
            }
        case .kvcPath, .kvcOperators, .kvcUndefined, .kvcNilScalar, .kvoPath, .kvoDependent, .kvoArrayProxy, .kvoSetProxy:
            value = interpretKeyValue(step, log)
        case .predicateEvaluate, .descriptorSort, .archiveRoundTrip, .notificationPost, .errorInfo, .bridgeRoundTrip, .progressTree:
            value = interpretAdditional(step)
        case .jsonRoundTrip, .plistRoundTrip:
            value = interpretSerialization(step)
        case .numberFormat, .dateFormat, .byteCountFormat, .durationFormat, .dateValue,
             .dateComponents, .calendarValue, .urlValue, .urlComponents, .dataValue,
             .uuidValue, .indexPathValue, .measurementValue:
            value = interpretValue(step.valueExperiment!)
        default:
            value = interpretExtended(step)
        }
        if let value {
            log.entries.append(["value": value])
        }
    }
    return log.entries
}

private func foundationFuzzValidID(_ id: String) -> Bool {
    let bytes = id.utf8
    func firstByte(_ byte: UInt8) -> Bool {
        (48...57).contains(byte) || (65...90).contains(byte) || (97...122).contains(byte) || byte == 95
    }
    guard let first = bytes.first, firstByte(first), bytes.count <= 80 else { return false }
    return bytes.dropFirst().allSatisfy { firstByte($0) || $0 == 45 || $0 == 46 }
}

func probe_Foundation_Fuzz_Interpreter(_ r: Recorder) {
    let batch = FoundationFuzzInput.read(FoundationFuzzBatch.self)
    guard batch.fuzz == 1, batch.module == "Foundation" else {
        FoundationFuzzInput.refuse("expected a Foundation format 1 batch")
    }
    var ids = Set<String>()
    for item in batch.cases {
        guard item.operationInventory != true || item.ops.isEmpty else {
            FoundationFuzzInput.refuse("operation inventory requires empty ops")
        }
        guard foundationFuzzValidID(item.id),
              ids.insert(item.id).inserted else {
            FoundationFuzzInput.refuse("invalid or duplicate case id")
        }
    }
    r.record("fuzz", ["format": 1, "module": "Foundation", "cases": batch.cases.count])
    for item in batch.cases {
        let marker = "NashiFuzz: case \(item.id)\n".utf8CString
        let written = marker.withUnsafeBufferPointer { write(STDERR_FILENO, $0.baseAddress, $0.count - 1) }
        guard written == marker.count - 1 else {
            FoundationFuzzInput.refuse("could not write the case marker")
        }
        if item.operationInventory == true {
            r.record("case " + item.id, FoundationFuzzOperation.Name.allCases.map(\.rawValue).sorted())
        } else {
            r.record("case " + item.id, interpretFoundationFuzzCase(item.ops))
        }
    }
}
