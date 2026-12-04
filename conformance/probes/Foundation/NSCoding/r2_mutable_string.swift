// SPDX-License-Identifier: Apache-2.0
// R2: NSMutableString("abc") read with ofClass: NSString.self: the string, whether it is an
// NSMutableString, and whether the cast to NSMutableString succeeds.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r2_mutable_string(_ r: Recorder) {
    let root = NSMutableString(string: "abc")

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let decoded = result as? NSString
    r.record("value", decoded.map { $0 as String })
    r.record("is_kind_mutable", decoded?.isKind(of: NSMutableString.self))
    r.record("cast_mutable", (result as? NSMutableString) != nil)
}
