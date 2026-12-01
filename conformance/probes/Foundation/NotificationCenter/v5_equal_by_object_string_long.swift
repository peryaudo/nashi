// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v5_equal_by_object_string_long(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v5_equal_by_object_string_long.A")
    let value: String = String(repeating: "\u{E9}", count: 40)
    let n = Notification(name: name, object: value)
    let m = n
    let k = Notification(name: name, object: String(repeating: "\u{E9}", count: 20) + String(repeating: "\u{E9}", count: 20))
    let d = Notification(name: name, object: String(repeating: "\u{E9}", count: 41))
    r.record("itself", n == n)
    r.record("copy", n == m)
    r.record("built_equal", n == k)
    r.record("different", n == d)
}
