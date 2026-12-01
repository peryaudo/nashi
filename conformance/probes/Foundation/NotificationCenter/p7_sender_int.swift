// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p7_sender_int(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
        var objects: [Any?] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p7_sender_int.A")
    let value: Int = 7
    let equal: Int = Int("7") ?? 0
    let different: Int = 8
    let token = center.addObserver(forName: name, object: value, queue: nil) { note in
        log.calls += 1
        log.objects.append(note.object)
    }
    var counts: [Int] = []
    for object in [value, equal, different] {
        let before = log.calls
        center.post(name: name, object: object)
        counts.append(log.calls - before)
    }
    r.record("calls_same_equal_different", counts)
    r.record("received_cast_back", log.objects.map { object -> String in
        guard let back = object as? Int else { return "<not Int>" }
        return "\(back)"
    })
    center.removeObserver(token)
}
