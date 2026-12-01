// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b7_anyhashable(_ r: Recorder) {
    let ns = NSNotification(name: Notification.Name("probe.NotificationCenter.b7_anyhashable.A"), object: nil, userInfo: nil)
    let value = ns as Notification
    r.record("equal", AnyHashable(ns) == AnyHashable(value))
    r.record("base_is_Notification", AnyHashable(ns).base is Notification)
    let set: Set<AnyHashable> = [AnyHashable(ns), AnyHashable(value)]
    r.record("set_count", set.count)
}
