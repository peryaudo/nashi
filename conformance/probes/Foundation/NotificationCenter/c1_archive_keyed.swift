// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_c1_archive_keyed(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.c1_archive_keyed.A")
    let ns = NSNotification(name: name, object: "probeObject" as NSString, userInfo: ["k": "v"])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: ns, requiringSecureCoding: false)
        r.record("threw", false)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = false
        let decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSNotification
        unarchiver.finishDecoding()
        r.record("is_nsnotification", decoded != nil)
        r.record("name", decoded?.name.rawValue ?? "")
        r.record("object", decoded?.object as? String ?? "")
        r.record("userInfo_count", decoded?.userInfo?.count ?? -1)
        r.record("userInfo_value", decoded?.userInfo?["k"] as? String ?? "")
        r.record("is_equal", decoded?.isEqual(ns) ?? false)
        r.record("identical", decoded === ns)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    }
}
