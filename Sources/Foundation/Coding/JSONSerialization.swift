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
        let value = try JSONCollectionValue.decode(from: data)
        return value.object
    }

    open class func data(withJSONObject obj: Any, options opt: WritingOptions = []) throws -> Data {
        guard opt.isEmpty else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        let value = try JSONCollectionValue(object: obj as AnyObject, depth: 0)
        guard value.isCollection else { throw invalidJSONObject(obj) }
        return try JSONEncoder().encode(value)
    }
}

private func invalidJSONObject(_ object: Any) -> EncodingError {
    .invalidValue(object, .init(codingPath: [], debugDescription: "Expected a JSON array or dictionary of JSON values."))
}

private enum JSONCollectionValue: Codable {
    case array([JSONCollectionValue])
    case dictionary([String: JSONCollectionValue])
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
        case .dictionary(let values): NSDictionary(dictionary: values.mapValues(\.object))
        case .string(let value): value as NSString
        case .boolean(let value): NSNumber(value: value)
        case .integer(let value): NSNumber(value: value)
        case .unsigned(let value): NSNumber(value: value)
        case .float(let value): NSNumber(value: value)
        case .double(let value): NSNumber(value: value)
        case .null: NSNull()
        }
    }

    static func decode(from data: Data) throws -> Self {
        do {
            let value = try JSONDecoder().decode(Self.self, from: data)
            if value.isCollection { return value }
        } catch {
            throw NSError(domain: NSCocoaErrorDomain, code: 3840, userInfo: [
                "NSDebugDescription": String(describing: error)
            ])
        }
        throw NSError(domain: NSCocoaErrorDomain, code: 3840, userInfo: [
            "NSDebugDescription": "JSON text did not start with array or object and option to allow fragments not set. around line 1, column 0.",
            "NSJSONSerializationErrorIndex": "0"
        ])
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode([String: Self].self) {
            self = .dictionary(value)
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

    init(object: AnyObject, depth: Int) throws {
        guard depth < 512 else { throw invalidJSONObject(object) }
        switch object {
        case let array as NSArray:
            self = .array(try (0..<array.count).map {
                try Self(object: array.object(at: $0) as AnyObject, depth: depth + 1)
            })
        case let dictionary as NSDictionary:
            var values: [String: Self] = [:]
            for key in dictionary.allKeys {
                guard let string = key as? String, let value = dictionary.object(forKey: key) else {
                    throw invalidJSONObject(dictionary)
                }
                values[string] = try Self(object: value as AnyObject, depth: depth + 1)
            }
            self = .dictionary(values)
        case let string as NSString:
            self = .string(string as String)
        case let number as NSNumber:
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
            throw invalidJSONObject(object)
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
        case .float(let value): try container.encode(value)
        case .double(let value): try container.encode(value)
        case .null: try container.encodeNil()
        }
    }
}
