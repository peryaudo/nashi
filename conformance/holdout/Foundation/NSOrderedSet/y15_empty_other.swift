// SPDX-License-Identifier: Apache-2.0
// Y15: decode one edited archive.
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

private func uid(_ value: Any) -> Int? {
    guard let contents = try? xmlArrayContents(value),
          let fields = xmlUIDFields(contents), fields.key == "CF$UID" else { return nil }
    return fields.index
}

private struct Archive {
    let plist: [String: Any]
    let format: PropertyListSerialization.PropertyListFormat
    let objects: [Any]
    let top: [String: Any]
    let rootIndex: Int
    let root: [String: Any]

    init?(_ data: Data) {
        var format = PropertyListSerialization.PropertyListFormat.binary
        guard let plist = (try? PropertyListSerialization.propertyList(
            from: data, options: [], format: &format)) as? [String: Any],
              let objects = plist["$objects"] as? [Any],
              let top = plist["$top"] as? [String: Any],
              let reference = top[NSKeyedArchiveRootObjectKey],
              let index = uid(reference), objects.indices.contains(index),
              let root = objects[index] as? [String: Any] else { return nil }
        self.plist = plist
        self.format = format
        self.objects = objects
        self.top = top
        self.rootIndex = index
        self.root = root
    }

    func resolve(_ reference: Any) -> Any? {
        guard let index = uid(reference), objects.indices.contains(index) else { return nil }
        return objects[index]
    }
}

// XML property lists represent keyed-archive references with CF$UID dictionaries.
private func xmlValue(_ value: Any) -> Any {
    if let index = uid(value) { return ["CF$UID": index] }
    if let list = value as? [Any] { return list.map(xmlValue) }
    if let dictionary = value as? [String: Any] { return dictionary.mapValues(xmlValue) }
    return value
}

private func leaf(_ value: Any) -> Any {
    guard let contents = try? xmlArrayContents(value) else { return "<non-leaf>" }
    if contents.hasPrefix("<string"), let string = value as? String { return string }
    guard let number = value as? NSNumber else { return "<non-leaf>" }
    if contents == "<true/>" { return ["boolean": true] }
    if contents == "<false/>" { return ["boolean": false] }
    if contents.hasPrefix("<real>") { return ["real": number.doubleValue] }
    if contents.hasPrefix("<integer>") { return ["integer": number.intValue] }
    return "<non-leaf>"
}

private func recordSet(_ r: Recorder, _ result: Any?) {
    r.record("result_is_nil", result == nil)
    r.record("is_array", result is NSArray)
    r.record("is_set", result is NSSet)
    guard let set = result as? NSOrderedSet else {
        r.record("is_ordered_set", false)
        return
    }
    r.record("is_ordered_set", set.isKind(of: NSOrderedSet.self))
    r.record("is_mutable", set.isKind(of: NSMutableOrderedSet.self))
    r.record("members", set.array.map(leaf))
}

private func recordError(_ r: Recorder, _ key: String, _ error: any Error) {
    let ns = error as NSError
    r.record(key, ["domain": ns.domain, "code": ns.code] as [String: Any])
}

func probe_Foundation_NSOrderedSet_y15_empty_other(_ r: Recorder) {
    do {
        let data = try NSKeyedArchiver.archivedData(
            withRootObject: NSOrderedSet(array: ["w", "e", "h"]), requiringSecureCoding: false)
        guard let archive = Archive(data) else {
            r.record("edit_applied", false)
            return
        }
        var root = archive.root
        if var list = root["NS.objects"] as? [Any], list.count >= 2 {
            list.removeAll()
            root["NS.objects"] = list
        } else {
            let keys = ["NS.object.0", "NS.object.1", "NS.object.2"]
            guard keys.allSatisfy({ root[$0] != nil }) else {
                r.record("edit_applied", false)
                return
            }
            for key in keys { root.removeValue(forKey: key) }
        }
        r.record("edit_applied", true)
        var objects = archive.objects
        objects[archive.rootIndex] = root
        var plist = archive.plist
        plist["$objects"] = objects
        let edited = try PropertyListSerialization.data(
            fromPropertyList: xmlValue(plist), format: .xml, options: 0)
        do {
            let decoded = try NSKeyedUnarchiver.unarchivedObject(
                ofClasses: [NSOrderedSet.self, NSString.self], from: edited)
            recordSet(r, decoded)
        } catch {
            recordError(r, "decode_error", error)
            recordSet(r, nil)
        }
    } catch {
        recordError(r, "archive_or_edit_error", error)
    }
}
