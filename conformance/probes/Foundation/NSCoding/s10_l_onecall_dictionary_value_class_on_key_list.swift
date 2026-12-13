// SPDX-License-Identifier: Apache-2.0
// S10 (g) the one-call unarchivedDictionary with keys [NSString.self, NSNumber.self] and objects [NSString.self] of ["k": 1].
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A decoded value as a JSON-able value.
private func plain(_ v: Any?) -> Any {
    guard let v = v else { return "<nil>" }
    if let s = v as? String { return s }
    if let d = v as? [AnyHashable: Any] {
        var out: [String: Any] = [:]
        for (k, x) in d { out[(k as? String) ?? ((k as? NSNumber).map { "n\($0.doubleValue)" } ?? "<key>")] = plain(x) }
        return ["dict": out]
    }
    if let a = v as? [Any] { return a.map { plain($0) } }
    if let n = v as? NSNumber { return n.doubleValue }
    return "<other>"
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
    return ["debug": clean(ns.userInfo[NSDebugDescriptionErrorKey] as? String), "localized": clean(ns.localizedDescription), "domain": ns.domain, "code": ns.code]
}

private func moduleName(_ type: Any.Type) -> String {
    let s = String(reflecting: type)
    return s.firstIndex(of: ".").map { String(s[s.startIndex..<$0]) } ?? ""
}

final class NSC_s10_l_onecall_dictionary_value_class_on_key_list_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_s10_l_onecall_dictionary_value_class_on_key_list_Node.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "v"), forKey: "v")
    }
}

func probe_Foundation_NSCoding_s10_l_onecall_dictionary_value_class_on_key_list(_ r: Recorder) {
    NSC_s10_l_onecall_dictionary_value_class_on_key_list_Node.inits = 0
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: NSDictionary(object: 1, forKey: "k" as NSString), requiringSecureCoding: true)
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses: [NSString.self, NSNumber.self], objectsOfClasses: [NSString.self], from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("error_text", errorText(caught, module: moduleName(NSC_s10_l_onecall_dictionary_value_class_on_key_list_Node.self)))
    r.record("result_is_nil", result == nil)
    r.record("values", plain(result))
    r.record("node_inits", NSC_s10_l_onecall_dictionary_value_class_on_key_list_Node.inits)
}
