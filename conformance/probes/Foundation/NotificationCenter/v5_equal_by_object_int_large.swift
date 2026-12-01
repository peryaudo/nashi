// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v5_equal_by_object_int_large(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v5_equal_by_object_int_large.A")
    let value: Int = Int.max
    let n = Notification(name: name, object: value)
    let m = n
    let k = Notification(name: name, object: Int("9223372036854775807") ?? 0)
    let d = Notification(name: name, object: Int.max - 1)
    r.record("itself", n == n)
    r.record("copy", n == m)
    r.record("built_equal", n == k)
    r.record("different", n == d)
}
