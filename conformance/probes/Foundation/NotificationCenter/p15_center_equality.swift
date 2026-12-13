// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p15_center_equality(_ r: Recorder) {
    let c1 = NotificationCenter()
    let c2 = NotificationCenter()
    r.record("equal_operator_empty", c1 == c2)
    r.record("is_equal_empty", c1.isEqual(c2))
    r.record("hash_equal_empty", c1.hash == c2.hash)
    r.record("equal_to_itself", c1 == c1)
    let name = Notification.Name("probe.NotificationCenter.p15_center_equality.A")
    let t1 = c1.addObserver(forName: name, object: nil, queue: nil) { _ in }
    let t2 = c2.addObserver(forName: name, object: nil, queue: nil) { _ in }
    r.record("equal_operator_registered", c1 == c2)
    c1.removeObserver(t1)
    c2.removeObserver(t2)
}
