// SPDX-License-Identifier: Apache-2.0
// R12 (g): ["k": ["j": ["i": 1]]] archived securely, read with a typed reader.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A decoded property-list value as a JSON-able value.
private func plain(_ v: Any?) -> Any {
    guard let v = v else { return "<nil>" }
    if let s = v as? String { return s }
    if let d = v as? [AnyHashable: Any] {
        var out: [String: Any] = [:]
        for (k, x) in d { out[(k as? String) ?? "<key>"] = plain(x) }
        return ["dict": out]
    }
    if let a = v as? [Any] { return a.map { plain($0) } }
    if let n = v as? NSNumber { return n.doubleValue }
    return "<other>"
}

func probe_Foundation_NSCoding_r12_nested_g_other(_ r: Recorder) {
    let root: Any = ["m": ["n": ["o": 9]]]
    let classes: [AnyClass] = [NSDictionary.self, NSString.self, NSNumber.self]
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses: [NSString.self], objectsOfClasses: classes, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_nil", result == nil)
    r.record("values", plain(result))
}
