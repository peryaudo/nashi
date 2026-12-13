// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_c1_archive_keyed_other(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.c1_archive_keyed_other.Z")
    let ns = NSNotification(name: name, object: "otherObject" as NSString, userInfo: ["first": "x", "second": "y"])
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
        r.record("userInfo_second", decoded?.userInfo?["second"] as? String ?? "")
        r.record("is_equal", decoded?.isEqual(ns) ?? false)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    }
}
