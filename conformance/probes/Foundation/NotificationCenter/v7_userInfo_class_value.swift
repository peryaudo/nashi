// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v7_userInfo_class_value(_ r: Recorder) {
    final class Thing {}
    let name = Notification.Name("probe.NotificationCenter.v7_userInfo_class_value.A")
    let thing = Thing()
    let other = Thing()
    r.record("same_instance", Notification(name: name, object: nil, userInfo: ["k": thing]) == Notification(name: name, object: nil, userInfo: ["k": thing]))
    r.record("two_instances", Notification(name: name, object: nil, userInfo: ["k": thing]) == Notification(name: name, object: nil, userInfo: ["k": other]))
}
