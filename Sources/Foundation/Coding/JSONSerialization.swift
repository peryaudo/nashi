// SPDX-License-Identifier: Apache-2.0
// The data-based entry points recorded in api-docs/Foundation.json.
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
    }

    public struct WritingOptions: OptionSet {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }
    }

    open class func jsonObject(with data: Data, options opt: ReadingOptions = []) throws -> Any {
        guard opt.isEmpty else {
            nashiUnimplemented("JSONSerialization.jsonObject(with:options:)")
        }
        let value: JSONCollectionValue
        do {
            value = try JSONDecoder().decode(JSONCollectionValue.self, from: data)
        } catch {
            throw CocoaError(.propertyListReadCorrupt)
        }
        guard value.isContainer else { throw CocoaError(.propertyListReadCorrupt) }
        return value.object
    }

    open class func data(withJSONObject obj: Any, options opt: WritingOptions = []) throws -> Data {
        guard opt.isEmpty else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        let value = JSONCollectionValue(object: obj as AnyObject, depth: 0)
        guard value.isContainer else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        return try JSONEncoder().encode(value)
    }
}

private enum JSONCollectionValue: Codable {
    case array([JSONCollectionValue])
    case dictionary([String: JSONCollectionValue])
    case string(String)
    case boolean(Bool)
    case integer(Int64)
    case unsigned(UInt64)
    case real(Double)
    case null

    var isContainer: Bool {
        switch self {
        case .array, .dictionary: return true
        default: return false
        }
    }

    var object: AnyObject {
        switch self {
        case .array(let values): return NSArray(array: values.map(\.object))
        case .dictionary(let values): return values.mapValues(\.object) as NSDictionary
        case .string(let value): return value as NSString
        case .boolean(let value): return NSNumber(value: value)
        case .integer(let value): return NSNumber(value: value)
        case .unsigned(let value): return NSNumber(value: value)
        case .real(let value): return NSNumber(value: value)
        case .null: return NSNull()
        }
    }

    init(object: AnyObject, depth: Int) {
        switch object {
        case let array as NSArray where depth < 512:
            self = .array((0..<array.count).map {
                Self(object: array.object(at: $0) as AnyObject, depth: depth + 1)
            })
        case let dictionary as NSDictionary where depth < 512:
            var entries: [String: Self] = [:]
            for key in dictionary.allKeys {
                guard let string = key as? String, let value = dictionary.object(forKey: key) else {
                    nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
                }
                entries[string] = Self(object: value as AnyObject, depth: depth + 1)
            }
            self = .dictionary(entries)
        case let string as NSString:
            self = .string(string as String)
        case let number as NSNumber:
            if number.isBoolean {
                self = .boolean(number.boolValue)
            } else {
                switch number.contents {
                case .integer(let value): self = .integer(value)
                case .unsigned(let value): self = .unsigned(value)
                case .float(let value): self = .real(Double(value))
                case .double(let value): self = .real(value)
                }
            }
        case is NSNull:
            self = .null
        default:
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .boolean(value)
        } else if let value = try? container.decode(Int64.self) {
            self = .integer(value)
        } else if let value = try? container.decode(UInt64.self) {
            self = .unsigned(value)
        } else if let value = try? container.decode(Double.self) {
            self = .real(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if var values = try? decoder.unkeyedContainer() {
            var result: [Self] = []
            while !values.isAtEnd {
                result.append(try values.decode(Self.self))
            }
            self = .array(result)
        } else {
            self = .dictionary(try container.decode([String: Self].self))
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .array(let value): try container.encode(value)
        case .dictionary(let value): try container.encode(value)
        case .string(let value): try container.encode(value)
        case .boolean(let value): try container.encode(value)
        case .integer(let value): try container.encode(value)
        case .unsigned(let value): try container.encode(value)
        case .real(let value):
            guard value.isFinite else {
                nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
            }
            try container.encode(value)
        case .null: try container.encodeNil()
        }
    }
}
