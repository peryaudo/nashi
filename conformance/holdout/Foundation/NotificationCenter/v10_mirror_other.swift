// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v10_mirror_other(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v10_mirror_other.A")
    let cases: [(String, Notification)] = [
        ("name_only", Notification(name: name)),
        ("object", Notification(name: name, object: "o")),
        ("userInfo", Notification(name: name, object: nil, userInfo: ["a": 1, "b": 2])),
        ("both", Notification(name: name, object: NSObject(), userInfo: ["a": 1, "b": 2])),
    ]
    for (key, note) in cases {
        let mirror = Mirror(reflecting: note)
        r.record(key + "_labels", mirror.children.map { $0.label ?? "<nil>" })
        r.record(key + "_style", String(describing: mirror.displayStyle))
        if let first = mirror.children.first {
            r.record(key + "_first_is_String", first.value is String)
            r.record(key + "_first", first.value as? String ?? "<not String>")
        }
    }
}
