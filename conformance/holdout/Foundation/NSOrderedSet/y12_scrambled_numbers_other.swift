// SPDX-License-Identifier: Apache-2.0
// Y12: member order across a secure round trip.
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

private func describe(_ value: Any, in archive: Archive) -> Any {
    if let list = value as? [Any] {
        return list.map { describe($0, in: archive) }
    }
    if let target = archive.resolve(value) {
        return ["reference": leaf(target)]
    }
    return leaf(value)
}

private func recordArchive(_ r: Recorder, _ archive: Archive) {
    r.record("format", archive.format == .binary ? "binary" : archive.format == .xml ? "xml" : "openStep")
    r.record("plist_keys", archive.plist.keys.sorted())
    r.record("archiver", archive.plist["$archiver"] as? String)
    r.record("version", archive.plist["$version"] as? Int)
    r.record("top_keys", archive.top.keys.sorted())
    r.record("objects_count", archive.objects.count)
    r.record("table_leaves", archive.objects.map(leaf))
    r.record("root_keys", archive.root.keys.sorted())
    let members = archive.root.filter { $0.key != "$class" }
    r.record("fields", members.mapValues { describe($0, in: archive) })
    if let reference = archive.root["$class"],
       let info = archive.resolve(reference) as? [String: Any] {
        r.record("classname", info["$classname"] as? String)
        r.record("classes", info["$classes"] as? [String])
    }
}

private func recordError(_ r: Recorder, _ key: String, _ error: any Error) {
    let ns = error as NSError
    r.record(key, ["domain": ns.domain, "code": ns.code] as [String: Any])
}

func probe_Foundation_NSOrderedSet_y12_scrambled_numbers_other(_ r: Recorder) {
    let root = NSMutableOrderedSet()
    for value in [14, 9, 6, 18, 1, 12, 4, 10, 19, 5, 15, 8, 13, 7, 0, 16, 3, 17, 11, 2] {
        root.add(NSNumber(value: value))
    }
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        if let archive = Archive(data) { recordArchive(r, archive) }
        let decoded = try NSKeyedUnarchiver.unarchivedObject(
            ofClasses: [NSMutableOrderedSet.self, NSNumber.self], from: data) as? NSOrderedSet
        r.record("decoded", decoded?.array.map(leaf))
        r.record("equal", decoded?.isEqual(root))
    } catch {
        recordError(r, "error", error)
    }
}
