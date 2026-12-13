// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_c4_archive_plain_object(_ r: Recorder) {
    final class Plain: NSObject, @unchecked Sendable {}
    let name = Notification.Name("probe.NotificationCenter.c4_archive_plain_object.A")
    let plain = Plain()
    let ns = NSNotification(name: name, object: plain, userInfo: nil)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: ns, requiringSecureCoding: false)
        r.record("threw", false)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    }
    withExtendedLifetime(plain) {}
}
