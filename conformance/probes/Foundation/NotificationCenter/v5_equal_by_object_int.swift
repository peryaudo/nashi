// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v5_equal_by_object_int(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v5_equal_by_object_int.A")
    let value: Int = 7
    let n = Notification(name: name, object: value)
    let m = n
    let k = Notification(name: name, object: Int("7") ?? 0)
    let d = Notification(name: name, object: 8 as Int)
    r.record("itself", n == n)
    r.record("copy", n == m)
    r.record("built_equal", n == k)
    r.record("different", n == d)
}
