// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v5_equal_by_object_string(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v5_equal_by_object_string.A")
    let value: String = "obj"
    let n = Notification(name: name, object: value)
    let m = n
    let k = Notification(name: name, object: String(String("jbo".reversed())))
    let d = Notification(name: name, object: "other")
    r.record("itself", n == n)
    r.record("copy", n == m)
    r.record("built_equal", n == k)
    r.record("different", n == d)
}
