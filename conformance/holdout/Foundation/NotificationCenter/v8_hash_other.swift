// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v8_hash_other(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v8_hash_other.A")
    let other = Notification.Name("probe.NotificationCenter.v8_hash_other.B")
    let o1 = NSObject()
    let o2 = NSObject()
    func same(_ a: Notification, _ b: Notification) -> Bool { a.hashValue == b.hashValue }
    var forward: [AnyHashable: Any] = [:]
    forward["a"] = "x"
    forward["b"] = "y"
    forward["c"] = "z"
    var backward: [AnyHashable: Any] = [:]
    backward["c"] = "z"
    backward["a"] = "x"
    backward["b"] = "y"
    r.record("equal_by_name", same(Notification(name: name), Notification(name: name)))
    r.record("differ_in_object", same(Notification(name: name, object: o1), Notification(name: name, object: o2)))
    r.record("differ_in_value", same(Notification(name: name, object: nil, userInfo: ["k": 1]), Notification(name: name, object: nil, userInfo: ["k": 2])))
    r.record("keys_other_order", same(Notification(name: name, object: nil, userInfo: forward), Notification(name: name, object: nil, userInfo: backward)))
    r.record("differ_in_name", same(Notification(name: name), Notification(name: other)))
    r.record("differ_in_keys", same(Notification(name: name, object: nil, userInfo: ["k": 1]), Notification(name: name, object: nil, userInfo: ["j": 1])))
    // Pairs that compare equal must hash equal; one Bool per pair, recorded beside whether the pair compared equal.
    let pairs: [(String, Notification, Notification)] = [
        ("name", Notification(name: name), Notification(name: name)),
        ("object", Notification(name: name, object: o1), Notification(name: name, object: o1)),
        ("nil_empty", Notification(name: name), Notification(name: name, object: nil, userInfo: [:])),
        ("empty_empty", Notification(name: name, object: nil, userInfo: [:]), Notification(name: name, object: nil, userInfo: [:])),
        ("k1_k1", Notification(name: name, object: nil, userInfo: ["k": 1]), Notification(name: name, object: nil, userInfo: ["k": 1])),
    ]
    for (key, a, b) in pairs {
        r.record("pair_" + key, [a == b, same(a, b)])
    }
}
