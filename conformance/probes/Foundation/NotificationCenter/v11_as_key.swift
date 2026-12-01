// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v11_as_key(_ r: Recorder) {
    let x = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key.x"))
    let x2 = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key.x"))
    let y = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key.y"))
    let z = Notification(name: Notification.Name("probe.NotificationCenter.v11_as_key.z"))
    r.record("set_count", Set([x, x2, y, z]).count)
    let table: [Notification: String] = [x: "found", y: "other"]
    let lookup = Notification(name: Notification.Name(rawValue: "probe.NotificationCenter.v11_as_key.x"))
    r.record("lookup", table[lookup] ?? "<missing>")
}
