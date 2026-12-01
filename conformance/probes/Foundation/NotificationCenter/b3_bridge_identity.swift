// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b3_bridge_identity(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var received: [Notification] = []
    }
    let log = Log()
    let name = Notification.Name("probe.NotificationCenter.b3_bridge_identity.A")
    let value = Notification(name: name)
    r.record("value_bridged_twice_identical", (value as NSNotification) === (value as NSNotification))
    let ns = NSNotification(name: name, object: nil, userInfo: ["k": 1])
    let roundTrip = (ns as Notification) as NSNotification
    r.record("object_round_trip_identical", roundTrip === ns)
    let center = NotificationCenter()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in log.received.append(note) }
    center.post(ns as Notification)
    center.removeObserver(token)
    r.record("calls", log.received.count)
    if let note = log.received.first {
        r.record("received_bridges_to_posted_object", (note as NSNotification) === ns)
    }
}
