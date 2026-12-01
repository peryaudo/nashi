// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k3_nsnotification_inits(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.k3_nsnotification_inits.A")
    let two = NSNotification(name: name, object: nil)
    let three = NSNotification(name: name, object: nil, userInfo: nil)
    r.record("two_name", two.name.rawValue)
    r.record("two_object_nil", two.object == nil)
    r.record("two_userInfo_nil", two.userInfo == nil)
    r.record("three_name", three.name.rawValue)
    r.record("three_object_nil", three.object == nil)
    r.record("three_userInfo_nil", three.userInfo == nil)
}
