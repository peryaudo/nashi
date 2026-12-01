// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k3_notification_defaults(_ r: Recorder) {
    let sender = NSObject()
    let name = Notification.Name("probe.NotificationCenter.k3_notification_defaults.A")
    let nameOnly = Notification(name: name)
    let withObject = Notification(name: name, object: sender)
    r.record("name_only_name", nameOnly.name.rawValue)
    r.record("name_only_object_nil", nameOnly.object == nil)
    r.record("name_only_userInfo_nil", nameOnly.userInfo == nil)
    r.record("with_object_name", withObject.name.rawValue)
    r.record("with_object_object_nil", withObject.object == nil)
    r.record("with_object_userInfo_nil", withObject.userInfo == nil)
}
