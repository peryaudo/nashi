// SPDX-License-Identifier: Apache-2.0
// R7: the same Swift error passed as the root as Any: whether it archives, and what decodes as
// NSError.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

struct NSC_r7_custom_error_any_Custom: Error, CustomNSError {
    static var errorDomain: String { "probe.custom" }
    var errorCode: Int { 5 }
    var errorUserInfo: [String: Any] { ["k": "v"] }
}

func probe_Foundation_NSCoding_r7_custom_error_any(_ r: Recorder) {
    let root: Any = NSC_r7_custom_error_any_Custom()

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
}
