// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v3_equal_by_name_other(_ r: Recorder) {
    let x = Notification(name: Notification.Name("p.q"))
    let x2 = Notification(name: Notification.Name("p.q"))
    let y = Notification(name: Notification.Name("p.Q"))
    let xRaw = Notification(name: Notification.Name(rawValue: "p.q"))
    r.record("same_name", x == x2)
    r.record("different_names", x == y)
    r.record("two_initializers", x == xRaw)
}
