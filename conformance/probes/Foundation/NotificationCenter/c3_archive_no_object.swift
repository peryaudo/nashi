// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_c3_archive_no_object(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.c3_archive_no_object.A")
    let ns = NSNotification(name: name, object: nil, userInfo: nil)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: ns, requiringSecureCoding: false)
        r.record("threw", false)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = false
        let decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSNotification
        unarchiver.finishDecoding()
        r.record("is_nsnotification", decoded != nil)
        r.record("object_nil", decoded?.object == nil)
        r.record("userInfo_nil", decoded?.userInfo == nil)
    } catch {
        let e = error as NSError
        r.record("threw", true)
        r.record("domain", e.domain)
        r.record("code", e.code)
    }
}
