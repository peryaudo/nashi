// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v11_as_key_other(_ r: Recorder) {
    let x = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key_other.x"))
    let x2 = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key_other.x"))
    let y = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key_other.y"))
    let z = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key_other.w"))
    r.record("set_count", Set([x, x2, y, z]).count)
    let table: [Notification: String] = [y: "other", z: "third", x2: "found"]
    let lookup = Notification(name: Notification.Name(rawValue: "probe.NotificationCenter.v11_as_key_other.x"))
    r.record("lookup", table[lookup] ?? "<missing>")
}
