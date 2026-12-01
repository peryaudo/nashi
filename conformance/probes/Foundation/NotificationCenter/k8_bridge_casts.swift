// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k8_bridge_casts(_ r: Recorder) {
    let ns = NSNotification(name: Notification.Name("probe.NotificationCenter.k8_bridge_casts.A"), object: nil, userInfo: nil)
    let value = Notification(name: Notification.Name("probe.NotificationCenter.k8_bridge_casts.B"))
    let toValue = ns as Notification
    let toObject = value as NSNotification
    r.record("to_value_name", toValue.name.rawValue)
    r.record("to_object_name", toObject.name.rawValue)
    r.record("reference_type_is_nsnotification", Notification.ReferenceType.self == NSNotification.self)
}
