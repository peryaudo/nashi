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
            nashiUnimplemented("JSONSerialization.jsonObject(with:options:)")
        }
        guard case .array = value else {
            nashiUnimplemented("JSONSerialization.jsonObject(with:options:)")
        }
        return value.object
    }

    open class func data(withJSONObject obj: Any, options opt: WritingOptions = []) throws -> Data {
        guard opt.isEmpty else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        let value = JSONWritableValue(object: obj as AnyObject, depth: 0)
        guard case .array = value else {
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
        return try JSONEncoder().encode(value)
    }
}

private enum JSONCollectionValue: Decodable {
    case array([JSONCollectionValue])
    case null

    var object: AnyObject {
        switch self {
        case .array(let values): return NSArray(array: values.map(\.object))
        case .null: return NSNull()
        }
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else {
            self = .array(try container.decode([Self].self))
        }
    }
}

private enum JSONWritableValue: Encodable {
    case array([JSONWritableValue])
    case null

    init(object: AnyObject, depth: Int) {
        switch object {
        case let array as NSArray where depth < 512:
            self = .array((0..<array.count).map {
                Self(object: array.object(at: $0) as AnyObject, depth: depth + 1)
            })
        case is NSNull:
            self = .null
        default:
            nashiUnimplemented("JSONSerialization.data(withJSONObject:options:)")
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .array(let value): try container.encode(value)
        case .null: try container.encodeNil()
        }
    }
}
