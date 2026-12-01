// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v9_description_other(_ r: Recorder) {
    let name = Notification.Name("n2.other")
    let cases: [(String, Notification)] = [
        ("name_only", Notification(name: name)),
        ("object_int", Notification(name: name, object: 8)),
        ("object_string", Notification(name: name, object: "t u")),
        ("userInfo_one", Notification(name: name, object: nil, userInfo: ["j": "v"])),
        ("userInfo_empty", Notification(name: name, object: nil, userInfo: [:])),
        ("all_three", Notification(name: name, object: "t", userInfo: [2: 3])),
    ]
    for (key, note) in cases {
        r.record(key, note.description)
        r.record(key + "_same_as_debug", note.description == note.debugDescription)
    }
    let plain = Notification(name: name)
    r.record("interpolated", "\(plain)")
    r.record("reflecting", String(reflecting: plain))
}
