// SPDX-License-Identifier: Apache-2.0
// Y9: secure round trip and allowed classes.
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

func probe_Foundation_NSOrderedSet_y9_secure_mutable_other(_ r: Recorder) {
    let root = NSMutableOrderedSet(array: ["p", "r", "m", "q"])
    let data: Data
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    } catch {
        recordError(r, "archive_error", error)
        return
    }
    r.record("archived", true)
    do {
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSOrderedSet.self, NSString.self], from: data)
        recordSet(r, decoded)
        if let mutable = decoded as? NSMutableOrderedSet {
            mutable.add("new")
            r.record("members_after_add", mutable.array.map(leaf))
        }
    } catch {
        recordError(r, "decode_error", error)
        recordSet(r, nil)
    }
}
