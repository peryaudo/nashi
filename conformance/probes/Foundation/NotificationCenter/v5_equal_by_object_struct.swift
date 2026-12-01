// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v5_equal_by_object_struct(_ r: Recorder) {
    struct Point {
        let x: Int
    }
    let name = Notification.Name("probe.NotificationCenter.v5_equal_by_object_struct.A")
    let value: Point = Point(x: 3)
    let n = Notification(name: name, object: value)
    let m = n
    let k = Notification(name: name, object: Point(x: 3))
    let d = Notification(name: name, object: Point(x: 4))
    r.record("itself", n == n)
    r.record("copy", n == m)
    r.record("built_equal", n == k)
    r.record("different", n == d)
}
