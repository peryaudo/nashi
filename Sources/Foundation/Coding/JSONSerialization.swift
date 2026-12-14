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
        guard let value = try? JSONDecoder().decode(JSONCollectionValue.self, from: data), value.isCollection else {
            nashiUnimplemented("JSONSerialization.jsonObject(with:options:)")
        }
        return value.object
    }

    open class func data(withJSONObject obj: Any, options opt: WritingOptions = []) throws -> Data {
        guard opt.isEmpty else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        let value = JSONCollectionValue(object: obj as AnyObject, depth: 0)
        guard value.isCollection else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        return try value.encoded(using: JSONEncoder())
    }
}

private enum JSONCollectionValue: Decodable {
    case array([JSONCollectionValue])
    case dictionary([(String, JSONCollectionValue)])
    case string(String)
    case boolean(Bool)
    case integer(Int64)
    case unsigned(UInt64)
    case float(Float)
    case double(Double)
    case null

    var isCollection: Bool {
        switch self {
        case .array, .dictionary: true
        default: false
        }
    }

    var object: AnyObject {
        switch self {
        case .array(let values): NSArray(array: values.map(\.object))
        case .dictionary(let values): NSDictionary(objects: values.map { $0.1.object }, forKeys: values.map { $0.0 as NSString })
        case .string(let value): value as NSString
        case .boolean(let value): NSNumber(value: value)
        case .integer(let value): NSNumber(value: value)
        case .unsigned(let value): NSNumber(value: value)
        case .float(let value): NSNumber(value: value)
        case .double(let value): NSNumber(value: value)
        case .null: NSNull()
        }
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode([String: Self].self) {
            self = .dictionary(Array(value))
        } else if let value = try? container.decode([Self].self) {
            self = .array(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Bool.self) {
            self = .boolean(value)
        } else if let value = try? container.decode(Int64.self) {
            self = .integer(value)
        } else if let value = try? container.decode(UInt64.self) {
            self = .unsigned(value)
        } else {
            self = .double(try container.decode(Double.self))
        }
    }

    init(object: AnyObject, depth: Int) {
        guard depth < 512 else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        switch object {
        case let array as NSArray:
            self = .array((0..<array.count).map {
                Self(object: array.object(at: $0) as AnyObject, depth: depth + 1)
            })
        case let dictionary as NSDictionary:
            self = .dictionary(dictionary.allKeys.map { key in
                guard let string = key as? String, let value = dictionary.object(forKey: key) else {
                    nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
                }
                return (string, Self(object: value as AnyObject, depth: depth + 1))
            })
        case let string as NSString:
            self = .string(string as String)
        case let number as NSNumber:
            guard number.doubleValue.isFinite else {
                nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
            }
            if number.isBoolean {
                self = .boolean(number.boolValue)
            } else {
                switch number.contents {
                case .integer(let value): self = .integer(value)
                case .unsigned(let value): self = .unsigned(value)
                case .float(let value): self = .float(value)
                case .double(let value): self = .double(value)
                }
            }
        case is NSNull:
            self = .null
        default:
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
    }

    func encoded(using encoder: JSONEncoder) throws -> Data {
        switch self {
        case .array(let values):
            var data = Data("[".utf8)
            for (index, value) in values.enumerated() {
                if index > 0 { data.append(0x2C) }
                data.append(try value.encoded(using: encoder))
            }
            data.append(0x5D)
            return data
        case .dictionary(let entries):
            var data = Data("{".utf8)
            for (index, entry) in entries.enumerated() {
                if index > 0 { data.append(0x2C) }
                data.append(try encoder.encode(entry.0))
                data.append(0x3A)
                data.append(try entry.1.encoded(using: encoder))
            }
            data.append(0x7D)
            return data
        case .string(let value): return try encoder.encode(value)
        case .boolean(let value): return try encoder.encode(value)
        case .integer(let value): return try encoder.encode(value)
        case .unsigned(let value): return try encoder.encode(value)
        case .float(let value): return try encoder.encode(value)
        case .double(let value): return try encoder.encode(value)
        case .null: return Data("null".utf8)
        }
    }
}
