// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b8_nsnotification_fields_other(_ r: Recorder) {
    struct Payload {
        let field: Int
    }
    let name = Notification.Name("probe.NotificationCenter.b8_nsnotification_fields_other.A")
    let none = NSNotification(name: name, object: nil, userInfo: nil)
    let empty = NSNotification(name: name, object: nil, userInfo: [:])
    let one = NSNotification(name: name, object: nil, userInfo: ["k": 1, "j": 2, "i": 3])
    r.record("userInfo_nil_given_nil", none.userInfo == nil)
    r.record("userInfo_nil_given_empty", empty.userInfo == nil)
    r.record("userInfo_count_given_empty", empty.userInfo?.count ?? -1)
    r.record("userInfo_count_given_one", one.userInfo?.count ?? -1)
    let structObject = NSNotification(name: name, object: Payload(field: -4), userInfo: nil)
    let payload = structObject.object as? Payload
    r.record("struct_cast_back", payload != nil)
    r.record("struct_field", payload?.field ?? -1)
    let intObject = NSNotification(name: name, object: 300, userInfo: nil)
    r.record("int_cast_back", intObject.object as? Int ?? -1)
}
