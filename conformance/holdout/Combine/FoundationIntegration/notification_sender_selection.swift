// SPDX-License-Identifier: Apache-2.0
// Spec memo N3.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_sender_selection(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("event")
    let selected = NSObject()
    let other = NSObject()
    var filtered: [Int] = []
    var unfiltered: [Int] = []
    let a = center.publisher(for: name, object: selected).sink { filtered.append($0.userInfo?["id"] as? Int ?? -1) }
    let b = center.publisher(for: name).sink { unfiltered.append($0.userInfo?["id"] as? Int ?? -1) }
    center.post(name: name, object: selected, userInfo: ["id": 8])
    center.post(name: name, object: other, userInfo: ["id": 5])
    center.post(name: name, object: nil, userInfo: ["id": 13])
    r.record("filtered", filtered)
    r.record("unfiltered", unfiltered)
    withExtendedLifetime((a, b)) {}
}
