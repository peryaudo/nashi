// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v12_hash_fields(_ r: Recorder) {
    let name = Notification.Name("probe.NotificationCenter.v12_hash_fields.A")
    var objects: [NSObject] = []
    for _ in 0..<16 { objects.append(NSObject()) }
    let byObject = objects.map { Notification(name: name, object: $0, userInfo: nil) }
    let byValue = (0..<16).map { Notification(name: name, object: nil, userInfo: ["k": $0]) }
    let byName = (0..<16).map { Notification(name: Notification.Name("probe.NotificationCenter.v12_hash_fields.N\($0)"), object: nil, userInfo: nil) }
    r.record("distinct_hashes_object_only", Set(byObject.map { $0.hashValue }).count)
    r.record("distinct_hashes_value_only", Set(byValue.map { $0.hashValue }).count)
    r.record("distinct_hashes_name_only", Set(byName.map { $0.hashValue }).count)
    withExtendedLifetime(objects) {}
}
