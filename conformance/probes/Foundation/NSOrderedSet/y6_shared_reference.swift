// SPDX-License-Identifier: Apache-2.0
// Y6: the same mutable string reached through two archive paths.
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

private func recordError(_ r: Recorder, _ key: String, _ error: any Error) {
    let ns = error as NSError
    r.record(key, ["domain": ns.domain, "code": ns.code] as [String: Any])
}

func probe_Foundation_NSOrderedSet_y6_shared_reference(_ r: Recorder) {
    let string = NSMutableString(string: "x")
    let set = NSOrderedSet(object: string)
    let root = NSArray(array: [set, string])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: false)
        guard let archive = Archive(data),
              let array = archive.root["NS.objects"] as? [Any], array.count == 2,
              let setEntry = archive.resolve(array[0]) as? [String: Any] else {
            r.record("read", false)
            return
        }
        r.record("objects_count", archive.objects.count)
        let first = (setEntry["NS.objects"] as? [Any])?.first ?? setEntry["NS.object.0"]
        let setUID = first.flatMap(uid)
        let arrayUID = uid(array[1])
        r.record("references_found", setUID != nil && arrayUID != nil)
        r.record("same_reference", setUID.map { $0 == arrayUID })
    } catch {
        recordError(r, "archive_error", error)
    }
}
