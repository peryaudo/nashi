// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_c2_archive_secure(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.c2_archive_secure.A")
    let ns = NSNotification(name: name, object: "probeObject" as NSString, userInfo: ["k": "v"])
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: ns, requiringSecureCoding: true)
        r.record("threw", false)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    }
}
