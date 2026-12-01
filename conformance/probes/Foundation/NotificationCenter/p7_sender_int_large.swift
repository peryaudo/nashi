// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p7_sender_int_large(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
        var objects: [Any?] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p7_sender_int_large.A")
    let value: Int = Int.max
    let equal: Int = Int("9223372036854775807") ?? 0
    let different: Int = Int.max - 1
    // The object the value converts to, held for the whole probe so that no later conversion
    // can take its address.
    let registered: AnyObject = value as AnyObject
    let token = center.addObserver(forName: name, object: registered, queue: nil) { note in
        log.calls += 1
        log.objects.append(note.object)
    }
    var counts: [Int] = []
    for object in [registered, value, equal, different] as [Any] {
        let before = log.calls
        center.post(name: name, object: object)
        counts.append(log.calls - before)
    }
    r.record("calls_registered_same_equal_different", counts)
    r.record("received_cast_back", log.objects.map { object -> String in
        guard let back = object as? Int else { return "<not Int>" }
        return "\(back)"
    })
    center.removeObserver(token)
    withExtendedLifetime(registered) {}
}
