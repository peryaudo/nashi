// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func recordArchivedContext(_ data: Data, label: String, into r: Recorder) {
    // Keep XML UIDs as dictionaries and distinguish integer elements from other scalars.
    let xml = String(decoding: data, as: UTF8.self)
        .replacingOccurrences(of: "<key>CF$UID</key>", with: "<key>probeUID</key>")
        .replacingOccurrences(of: "<integer>", with: "<string>integer:")
        .replacingOccurrences(of: "</integer>", with: "</string>")

    func integer(_ value: Any?) -> Int? {
        guard let scalar = value as? String, scalar.hasPrefix("integer:") else { return nil }
        return Int(scalar.dropFirst("integer:".count))
    }

    guard let plist = try? PropertyListSerialization.propertyList(from: Data(xml.utf8), options: [], format: nil),
          let archive = plist as? [String: Any],
          let objects = archive["$objects"] as? [Any],
          let top = archive["$top"] as? [String: Any] else {
        r.record(label + ".attributesRead", false)
        return
    }

    func resolve(_ value: Any?) -> Any? {
        guard let fields = value as? [String: Any], let uid = fields["probeUID"] else { return value }
        guard let index = integer(uid), objects.indices.contains(index) else { return nil }
        return objects[index]
    }

    guard let root = resolve(top[NSKeyedArchiveRootObjectKey]) as? [String: Any],
          let attributes = resolve(root["NS.attributes"]) as? [String: Any],
          let keys = resolve(attributes["NS.keys"]) as? [Any],
          let values = resolve(attributes["NS.objects"]) as? [Any],
          keys.count == values.count else {
        r.record(label + ".attributesRead", false)
        return
    }

    let index = keys.firstIndex { resolve($0) as? String == "formattingContext" }
    r.record(label + ".attributesRead", true)
    r.record(label + ".hasFormattingContext", index != nil)
    if let index {
        r.record(label + ".archivedInteger", integer(resolve(values[index])))
    }
}

func probe_Foundation_DateFormatter_coding_round_trip_formatting_context(_ r: Recorder) {
    let contexts: [(String, Formatter.Context)] = [
        ("unknown", .unknown),
        ("dynamic", .dynamic),
        ("listItem", .listItem),
        ("beginningOfSentence", .beginningOfSentence),
        ("middleOfSentence", .middleOfSentence),
        ("raw6", Formatter.Context(rawValue: 6)!),
    ]
    for (label, context) in contexts {
        let formatter = DateFormatter()
        formatter.formattingContext = context
        let archiver = NSKeyedArchiver(requiringSecureCoding: false)
        archiver.outputFormat = .xml
        archiver.encode(formatter, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()
        let data = archiver.encodedData
        recordArchivedContext(data, label: label, into: r)
        do {
            let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
            decoder.requiresSecureCoding = false
            let decoded = try decoder.decodeTopLevelObject(forKey: NSKeyedArchiveRootObjectKey) as? DateFormatter
            r.record(label + ".decodedRawValue", decoded.map { Int($0.formattingContext.rawValue) })
        } catch {
            r.record(label + ".decodeThrew", true)
        }
    }
}
