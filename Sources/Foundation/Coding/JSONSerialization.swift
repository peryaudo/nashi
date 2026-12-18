// SPDX-License-Identifier: Apache-2.0
// The members recorded in api-docs/Foundation.json; docs/spec/Foundation/JSONSerialization.md.
// NSSet.md Z8 records the Foundation null object at the JSON boundary.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSJSONSerialization)
open class JSONSerialization: NSObject {
    public struct ReadingOptions: OptionSet {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static var mutableContainers: JSONSerialization.ReadingOptions {
            Self(rawValue: 1)
        }

        public static var mutableLeaves: JSONSerialization.ReadingOptions {
            Self(rawValue: 2)
        }

        public static var fragmentsAllowed: JSONSerialization.ReadingOptions {
            Self(rawValue: 4)
        }

        @available(iOS, deprecated: 27.3, renamed: "fragmentsAllowed")
        @available(macOS, deprecated: 27.3, renamed: "fragmentsAllowed")
        @available(tvOS, deprecated: 27.3, renamed: "fragmentsAllowed")
        @available(watchOS, deprecated: 27.3, renamed: "fragmentsAllowed")
        @available(visionOS, deprecated: 27.3, renamed: "fragmentsAllowed")
        @available(macCatalyst, deprecated: 27.3, renamed: "fragmentsAllowed")
        public static var allowFragments: JSONSerialization.ReadingOptions {
            Self(rawValue: 4)
        }

        @available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
        public static var json5Allowed: JSONSerialization.ReadingOptions {
            Self(rawValue: 8)
        }

        @available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
        public static var topLevelDictionaryAssumed: JSONSerialization.ReadingOptions {
            Self(rawValue: 16)
        }
    }

    public struct WritingOptions: OptionSet, Sendable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static var prettyPrinted: JSONSerialization.WritingOptions {
            Self(rawValue: 1)
        }

        @available(iOS 11.0, macOS 10.13, tvOS 11.0, watchOS 4.0, *)
        public static var sortedKeys: JSONSerialization.WritingOptions {
            Self(rawValue: 2)
        }

        public static var fragmentsAllowed: JSONSerialization.WritingOptions {
            Self(rawValue: 4)
        }

        @available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
        public static var withoutEscapingSlashes: JSONSerialization.WritingOptions {
            Self(rawValue: 8)
        }
    }

    open class func jsonObject(with data: Data, options opt: ReadingOptions = []) throws -> Any {
        var reader = try JSONSerializationReader(data, options: opt)
        return try reader.read()
    }

    open class func jsonObject(with stream: InputStream, options opt: ReadingOptions = []) throws -> Any {
        precondition(stream.streamStatus != .notOpen, "JSON input stream must be open")
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 8192)
        while true {
            let count = stream.read(&buffer, maxLength: buffer.count)
            if count < 0 {
                guard let cause = stream.streamError else {
                    preconditionFailure("A failed JSON input stream read must provide a stream error")
                }
                throw NSError(domain: NSCocoaErrorDomain, code: 3840, userInfo: [
                    NSUnderlyingErrorKey: cause as NSError
                ])
            }
            guard count <= buffer.count else {
                // The oracle timed out on an oversized read count. Fail before consuming bytes.
                var userInfo: [String: Any] = [:]
                if let cause = stream.streamError {
                    userInfo[NSUnderlyingErrorKey] = cause as NSError
                }
                throw NSError(domain: NSCocoaErrorDomain, code: 3840, userInfo: userInfo)
            }
            if count == 0 { return try jsonObject(with: data, options: opt) }
            data.append(contentsOf: buffer.prefix(count))
        }
    }

    open class func isValidJSONObject(_ obj: Any) -> Bool {
        JSONSerializationValue.root(obj, fragments: false)?.hasValidStrings == true
    }

    open class func writeJSONObject(
        _ obj: Any, to stream: OutputStream, options opt: WritingOptions = [], error: NSErrorPointer
    ) -> Int {
        precondition(stream.streamStatus != .notOpen, "JSON output stream must be open")
        do {
            let writer = try makeWriter(for: obj, options: opt)
            var total = 0
            for chunk in writer.chunks {
                let bytes = Array(chunk.utf8)
                let writeError: CocoaError.Code? = bytes.withUnsafeBufferPointer { buffer in
                    var offset = 0
                    var emptyWrites = 0
                    while offset < buffer.count {
                        let remaining = buffer.count - offset
                        let capacity = stream.remainingBufferCapacity ?? remaining
                        // A nonempty write to an exhausted buffer records ENOMEM.
                        let length = min(remaining, max(1, capacity))
                        let count = stream.write(buffer.baseAddress! + offset, maxLength: length)
                        if count == 0 {
                            emptyWrites += 1
                            if emptyWrites > 10 { return .fileWriteOutOfSpace }
                            continue
                        }
                        guard (1...length).contains(count) else { return .fileWriteUnknown }
                        offset += count
                    }
                    return nil
                }
                if let writeError {
                    error?.pointee = CocoaError(writeError) as NSError
                    return -1
                }
                total += bytes.count
            }
            return total
        } catch let failure {
            error?.pointee = failure as NSError
            return 0
        }
    }

    open class func data(withJSONObject obj: Any, options opt: WritingOptions = []) throws -> Data {
        let writer = try makeWriter(for: obj, options: opt)
        return Data(writer.chunks.joined().utf8)
    }

    private class func makeWriter(for obj: Any, options opt: WritingOptions) throws -> JSONSerializationWriter {
        guard let value = JSONSerializationValue.root(obj, fragments: opt.contains(.fragmentsAllowed)) else {
            preconditionFailure("Invalid object for JSON serialization")
        }
        var writer = JSONSerializationWriter(options: opt)
        try writer.write(value, depth: 0)
        return writer
    }
}

private enum JSONSerializationValue {
    case array([Self])
    case object([(NSString, Self)])
    case string(NSString)
    case number(NSNumber)
    case null

    var hasValidStrings: Bool {
        switch self {
        case .array(let values):
            return values.allSatisfy { $0.hasValidStrings }
        case .object(let members):
            return members.allSatisfy { $0.1.hasValidStrings }
        case .string(let string):
            return jsonString(string) != nil
        case .number, .null:
            return true
        }
    }

    static func root(_ value: Any, fragments: Bool) -> Self? {
        let object = value as AnyObject
        guard fragments || object is NSArray || object is NSDictionary else { return nil }
        return Self(object, depth: 0)
    }

    init?(_ object: AnyObject, depth: Int) {
        guard depth < 512 else { return nil }
        switch object {
        case let array as NSArray:
            var values: [Self] = []
            for index in 0..<array.count {
                guard let value = Self(array.object(at: index) as AnyObject, depth: depth + 1) else { return nil }
                values.append(value)
            }
            self = .array(values)
        case let dictionary as NSDictionary:
            var members: [(NSString, Self)] = []
            for key in dictionary.allKeys {
                guard let string = key as? NSString,
                      let member = dictionary.object(forKey: key),
                      let value = Self(member as AnyObject, depth: depth + 1) else { return nil }
                members.append((string, value))
            }
            self = .object(members)
        case let string as NSString:
            self = .string(string)
        case let number as NSNumber where number.doubleValue.isFinite:
            self = .number(number)
        case is NSNull:
            self = .null
        default:
            return nil
        }
    }
}

private func jsonString(_ object: NSString) -> String? {
    let units = (0..<object.length).map { object.character(at: $0) }
    let string = String(decoding: units, as: UTF16.self)
    return string.utf16.elementsEqual(units) ? string : nil
}

private struct JSONSerializationWriter {
    let options: JSONSerialization.WritingOptions
    var chunks: [String] = []

    var pretty: Bool { options.contains(.prettyPrinted) }

    mutating func write(_ value: JSONSerializationValue, depth: Int) throws {
        switch value {
        case .array(let values):
            chunks.append("[")
            for (index, member) in values.enumerated() {
                separator(index, depth: depth + 1)
                try write(member, depth: depth + 1)
            }
            close("]", empty: values.isEmpty, depth: depth)
        case .object(let members):
            let ordered = options.contains(.sortedKeys) ? members.sorted {
                String.StandardComparator.localizedStandard.compare($0.0 as String, $1.0 as String) == .orderedAscending
            } : members
            chunks.append("{")
            for (index, member) in ordered.enumerated() {
                separator(index, depth: depth + 1)
                try quote(member.0)
                chunks.append(pretty ? " : " : ":")
                try write(member.1, depth: depth + 1)
            }
            close("}", empty: members.isEmpty, depth: depth)
        case .string(let string):
            try quote(string)
        case .number(let number):
            if number.isBoolean {
                chunks.append(number.boolValue ? "true" : "false")
            } else if number is NSDecimalNumber {
                chunks.append(number.stringValue)
            } else {
                switch number.contents {
                case .float, .double: chunks.append(String(format: "%.17g", number.doubleValue))
                default: chunks.append(number.stringValue)
                }
            }
        case .null:
            chunks.append("null")
        }
    }

    mutating func separator(_ index: Int, depth: Int) {
        if index > 0 { chunks.append(",") }
        if pretty { newline(depth) }
    }

    mutating func close(_ token: String, empty: Bool, depth: Int) {
        if pretty {
            if empty { chunks.append("\n") }
            newline(depth)
        }
        chunks.append(token)
    }

    mutating func newline(_ depth: Int) {
        chunks.append("\n")
        if depth > 0 { chunks.append(String(repeating: "  ", count: depth)) }
    }

    mutating func quote(_ object: NSString) throws {
        guard let string = jsonString(object) else {
            throw NSError(domain: NSCocoaErrorDomain, code: 3852)
        }
        var text = "\""
        for scalar in string.unicodeScalars {
            switch scalar.value {
            case 0x22: text += "\\\""
            case 0x5C: text += "\\\\"
            case 0x2F where !options.contains(.withoutEscapingSlashes): text += "\\/"
            case 8: text += "\\b"
            case 9: text += "\\t"
            case 10: text += "\\n"
            case 12: text += "\\f"
            case 13: text += "\\r"
            case 0..<32:
                let hex = String(scalar.value, radix: 16)
                text += (hex.count == 1 ? "\\u000" : "\\u00") + hex
            default: text.unicodeScalars.append(scalar)
            }
        }
        text += "\""
        chunks.append(text)
    }
}
