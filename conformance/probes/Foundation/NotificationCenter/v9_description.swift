// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v9_description(_ r: Recorder) {
    let name = Notification.Name("n1")
    let cases: [(String, Notification)] = [
        ("name_only", Notification(name: name)),
        ("object_int", Notification(name: name, object: 7)),
        ("object_string", Notification(name: name, object: "s")),
        ("userInfo_one", Notification(name: name, object: nil, userInfo: ["k": 1])),
        ("userInfo_empty", Notification(name: name, object: nil, userInfo: [:])),
        ("all_three", Notification(name: name, object: 7, userInfo: ["k": 1])),
    ]
    for (key, note) in cases {
        r.record(key, note.description)
        r.record(key + "_same_as_debug", note.description == note.debugDescription)
    }
    let plain = Notification(name: name)
    r.record("interpolated", "\(plain)")
    r.record("reflecting", String(reflecting: plain))
}
