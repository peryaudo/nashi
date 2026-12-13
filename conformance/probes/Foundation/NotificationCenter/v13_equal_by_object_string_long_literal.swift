// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v13_equal_by_object_string_long_literal(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v13_equal_by_object_string_long_literal.A")
    let n = Notification(name: name, object: "a literal string that is longer than fifteen bytes")
    let m = Notification(name: name, object: "a literal string that is longer than fifteen bytes")
    let built = Notification(name: name, object: String(repeating: "a literal string ", count: 1) + "that is longer than fifteen bytes")
    let ns = NSNotification(name: name, object: "a literal string that is longer than fifteen bytes")
    let ms = NSNotification(name: name, object: "a literal string that is longer than fifteen bytes")
    let builtNS = NSNotification(name: name, object: String(repeating: "a literal string ", count: 1) + "that is longer than fifteen bytes")
    r.record("same_literal_twice", n == m)
    r.record("literal_vs_built", n == built)
    r.record("ns_same_literal_twice", ns.isEqual(ms))
    r.record("ns_literal_vs_built", ns.isEqual(builtNS))
}
