// SPDX-License-Identifier: Apache-2.0
// R6: NSError(domain:code:userInfo:) with a string and a number in userInfo, round-tripped:
// domain, code and the two values.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r6_error_userinfo(_ r: Recorder) {
    let root = NSError(domain: "probe.domain", code: 7, userInfo: ["k": "v", "n": 3])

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
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSError.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let decoded = result as? NSError
    r.record("domain", decoded?.domain)
    r.record("code", decoded?.code)
    r.record("k", decoded?.userInfo["k"] as? String)
    r.record("n", (decoded?.userInfo["n"] as? NSNumber)?.intValue)
}
