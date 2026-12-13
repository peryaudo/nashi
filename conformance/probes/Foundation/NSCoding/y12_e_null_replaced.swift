// SPDX-License-Identifier: Apache-2.0
// Y12 (e): element 0 of $objects replaced by the string "y".
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// An error's debug description and localized description, module and addresses replaced.
private func errorText(_ error: (any Error)?, module: String) -> [String: Any] {
    guard let error = error else { return ["none": true] }
    let ns = error as NSError
    func clean(_ s: String?) -> Any {
        guard var t = s else { return "<nil>" }
        if !module.isEmpty { t = t.replacingOccurrences(of: module, with: "<module>") }
        var out = ""
        var i = t.startIndex
        while i < t.endIndex {
            if t[i] == "0", t.index(after: i) < t.endIndex, t[t.index(after: i)] == "x" {
                var j = t.index(i, offsetBy: 2)
                while j < t.endIndex, t[j].isHexDigit { j = t.index(after: j) }
                out += "0x?"
                i = j
            } else {
                out.append(t[i])
                i = t.index(after: i)
            }
        }
        while let open = out.range(of: " [/"), let close = out[open.upperBound...].firstIndex(of: "]") { out.removeSubrange(open.lowerBound...close) }
        return out
    }
    return ["localized": clean(ns.localizedDescription), "domain": ns.domain, "code": ns.code]
}

private func moduleName(_ type: Any.Type) -> String {
    let s = String(reflecting: type)
    return s.firstIndex(of: ".").map { String(s[s.startIndex..<$0]) } ?? ""
}

private final class NSC_y12_e_null_replaced_Marker: NSObject {}

func probe_Foundation_NSCoding_y12_e_null_replaced(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: "abc" as NSString, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    var format = PropertyListSerialization.PropertyListFormat.binary
    guard let plist = (try? PropertyListSerialization.propertyList(from: data, options: [.mutableContainers], format: &format)) as? NSMutableDictionary else {
        r.record("read", false)
        return
    }
    var applied = false
    if let objects = plist["$objects"] as? NSMutableArray, objects.count > 0 { objects[0] = "y"; applied = (objects[0] as? String) == "y" }
    r.record("edit_applied", applied)
    guard let edited = try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0) else {
        r.record("serialized", false)
        return
    }
    var threw = false
    var caught: (any Error)? = nil
    var result: NSString? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: edited)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("error_text", errorText(caught, module: moduleName(NSC_y12_e_null_replaced_Marker.self)))
    r.record("result", result.map { $0 as String })
}
