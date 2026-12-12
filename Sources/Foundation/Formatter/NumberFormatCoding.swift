// SPDX-License-Identifier: Apache-2.0
// The keyed-coding subset needed by NumberFormatter. See docs/spec/Foundation/NSCoding.md
// [KAm], [KUm], c1_error_code_values, c2_root_object_key, a8_root_key_plist, and NumberFormatter's coding_* probes.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public let NSKeyedArchiveRootObjectKey = "root"

private enum AttributeValue: Codable {
    case text(String), integer(Int), real(Double), flag(Bool), data(Data), number(StoredNumber)

    init(_ value: Any) throws {
        switch value {
        case let text as String: self = .text(text)
        case let flag as Bool: self = .flag(flag)
        case let integer as Int: self = .integer(integer)
        case let real as Double: self = .real(real)
        case let data as Data: self = .data(data)
        case let number as NSNumber: self = .number(StoredNumber(number))
        default: throw CocoaError(.init(rawValue: 4866))
        }
    }

    var value: Any {
        switch self {
        case .text(let text): text
        case .integer(let integer): integer
        case .real(let real): real
        case .flag(let flag): flag
        case .data(let data): data
        case .number(let number): number.number
        }
    }
}

private struct ArchivedFormat: Codable {
    var settings: NumberSettings
    var attributes: [String: [String: AttributeValue]]

    init(_ state: NumberFormatState) throws {
        settings = state.settings
        attributes = try state.attributes.mapValues { try $0.mapValues(AttributeValue.init) }
    }

    var state: NumberFormatState {
        NumberFormatState(settings: settings, attributes: attributes.mapValues { $0.mapValues(\.value) })
    }
}

private struct KeyedArchive: Codable {
    enum CodingKeys: String, CodingKey {
        case archiver = "$archiver", version = "$version", top = "$top", objects = "$objects"
    }

    var archiver = "NSKeyedArchiver"
    var version = 100000
    var top: [String: Int]
    var objects: [ArchivedFormat]
}

@objc(NSKeyedArchiver)
open class NSKeyedArchiver: NSCoder {
    var numberFormat: NumberFormatState?

    open class func archivedData(withRootObject object: Any, requiringSecureCoding secure: Bool) throws -> Data {
        if secure && !(object is NSSecureCoding) { throw CocoaError(.init(rawValue: 4866)) }
        guard let formatter = object as? NumberFormatter else {
            nashiUnimplemented("NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)")
        }
        let encoder = NSKeyedArchiver()
        formatter.encode(with: encoder)
        guard let state = encoder.numberFormat else { throw CocoaError(.init(rawValue: 4866)) }
        let archive = try KeyedArchive(top: [NSKeyedArchiveRootObjectKey: 0], objects: [ArchivedFormat(state)])
        return try PropertyListEncoder().encode(archive)
    }
}

@objc(NSKeyedUnarchiver)
open class NSKeyedUnarchiver: NSCoder {
    private let archive: KeyedArchive
    private var root: NumberFormatter?
    var numberFormat: NumberFormatState?
    open var requiresSecureCoding = true

    public init(forReadingFrom data: Data) throws {
        archive = try PropertyListDecoder().decode(KeyedArchive.self, from: data)
        guard archive.archiver == "NSKeyedArchiver", archive.version == 100000,
              archive.top.values.allSatisfy(archive.objects.indices.contains) else {
            throw CocoaError(.init(rawValue: 4864))
        }
        super.init()
    }

    open func decodeObject(forKey key: String) -> Any? {
        guard !requiresSecureCoding, let index = archive.top[key] else { return nil }
        if let root { return root }
        numberFormat = archive.objects[index].state
        root = NumberFormatter(coder: self)
        return root
    }
}
