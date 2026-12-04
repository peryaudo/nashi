// SPDX-License-Identifier: Apache-2.0
// R8: as the public probe r8_notification_secure, with another name and userInfo: whether
// archivedData(withRootObject:requiringSecureCoding: true) throws (domain and code). May end
// the process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r8_notification_secure_other(_ r: Recorder) {
    let root = NSNotification(name: .init("probe.n.other"), object: nil, userInfo: ["j": "w"])
    var threw = false
    var caught: (any Error)? = nil
    var data: Data? = nil
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("data_length_positive", data.map { $0.count > 0 })
}
