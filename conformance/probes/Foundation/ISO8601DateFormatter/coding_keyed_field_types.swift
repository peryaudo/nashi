// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func fieldType(_ value: Any) -> String {
    if let number = value as? NSNumber {
        // The property-list tags distinguish booleans from integers that bridge to NSNumber.
        if let data = try? PropertyListSerialization.data(fromPropertyList: [number], format: .xml, options: 0) {
            let xml = String(decoding: data, as: UTF8.self)
            if xml.contains("<true/>") || xml.contains("<false/>") { return "boolean" }
            if xml.contains("<real>") { return "real" }
            if xml.contains("<integer>") { return "integer" }
        }
        return "number"
    }
    if value is String { return "string" }
    if value is Data { return "data" }
    if value is Date { return "date" }
    if value is [Any] { return "array" }
    if let dictionary = value as? [String: Any] {
        return dictionary.keys.sorted() == ["CF$UID"] ? "object reference" : "dictionary"
    }
    return "object reference"
}

func probe_Foundation_ISO8601DateFormatter_coding_keyed_field_types(_ r: Recorder) {
    let formatter = ISO8601DateFormatter()
    formatter.timeZone = TimeZone(identifier: "Europe/Paris")!
    formatter.formatOptions = [.withFullDate]
    let writer = NSKeyedArchiver(requiringSecureCoding: false)
    formatter.encode(with: writer)
    writer.finishEncoding()

    let data = writer.encodedData
    let archive = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    guard let fields = (archive as? [String: Any])?["$top"] as? [String: Any] else {
        r.record("fields", nil)
        return
    }
    let types = fields.mapValues(fieldType)
    r.record("fields", types)

    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("timeZoneObjectFields", nil)
        return
    }
    reader.decodingFailurePolicy = .setErrorAndReturn
    let references = types.keys.sorted().filter { types[$0] == "object reference" }
    let timeZoneFields = references.filter {
        reader.decodeObject(of: NSTimeZone.self, forKey: $0) != nil
    }
    reader.finishDecoding()
    r.record("timeZoneObjectFields", timeZoneFields)
}
