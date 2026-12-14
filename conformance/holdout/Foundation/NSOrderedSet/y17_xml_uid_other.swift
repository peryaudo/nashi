// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func xmlArrayContents(_ value: Any) throws -> String {
    let data = try PropertyListSerialization.data(fromPropertyList: [value], format: .xml, options: 0)
    let xml = String(decoding: data, as: UTF8.self)
    guard let start = xml.range(of: "<array>"),
          let end = xml.range(of: "</array>", range: start.upperBound..<xml.endIndex) else {
        return ""
    }
    return xml[start.upperBound..<end.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
}

private func xmlUIDFields(_ contents: String) -> (key: String, index: Int)? {
    let compact = contents.filter { !$0.isWhitespace }
    guard compact.hasPrefix("<dict><key>"), compact.hasSuffix("</integer></dict>"),
          let separator = compact.range(of: "</key><integer>") else { return nil }
    let key = compact.dropFirst("<dict><key>".count)
        .prefix { $0 != "<" }
    let digits = compact[separator.upperBound...].dropLast("</integer></dict>".count)
    guard let index = Int(digits) else { return nil }
    return (String(key), index)
}

func probe_Foundation_NSOrderedSet_y17_xml_uid_other(_ r: Recorder) {
    let root = NSMutableOrderedSet(array: ["z", "x"])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: false)
        let value = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        guard let plist = value as? [String: Any],
              let top = plist["$top"] as? [String: Any],
              let reference = top[NSKeyedArchiveRootObjectKey] else {
            r.record("read", false)
            return
        }
        r.record("read", true)
        let contents = try xmlArrayContents(reference)
        r.record("wrote_xml", true)
        if let fields = xmlUIDFields(contents) {
            r.record("key", fields.key)
            r.record("index", fields.index)
        } else {
            r.record("array_contents", contents)
        }
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
