// SPDX-License-Identifier: Apache-2.0
// R6: as the public probe r6_error_userinfo, with domain "probe.other", code -2 and a nested array
// in userInfo.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r6_error_userinfo_other(_ r: Recorder) {
    let root = NSError(domain: "probe.other", code: -2, userInfo: ["list": ["a", "b"], "t": "w"])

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
    r.record("t", decoded?.userInfo["t"] as? String)
    r.record("list", (decoded?.userInfo["list"] as? [Any])?.map { ($0 as? String) ?? "other" })
}
