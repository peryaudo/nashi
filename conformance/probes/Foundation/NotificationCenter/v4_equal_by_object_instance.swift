// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v4_equal_by_object_instance(_ r: Recorder) {
    final class Thing {}
    let name = Notification.Name("probe.NotificationCenter.v4_equal_by_object_instance.A")
    let thing = Thing()
    let other = Thing()
    let s1 = NSMutableString(string: "x")
    let s2 = NSMutableString(string: "x")
    r.record("same_instance", Notification(name: name, object: thing) == Notification(name: name, object: thing))
    r.record("two_instances", Notification(name: name, object: thing) == Notification(name: name, object: other))
    r.record("equal_strings_isEqual", s1.isEqual(s2))
    r.record("equal_strings", Notification(name: name, object: s1) == Notification(name: name, object: s2))
    r.record("object_vs_nil", Notification(name: name, object: thing) == Notification(name: name))
}
