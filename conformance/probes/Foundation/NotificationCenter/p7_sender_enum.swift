// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p7_sender_enum(_ r: Recorder) {
    enum Kind {
        case first
        case second
    }
    final class Log: @unchecked Sendable {
        var calls = 0
        var objects: [Any?] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p7_sender_enum.A")
    let value: Kind = .first
    let equal: Kind = .first
    let different: Kind = .second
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
        guard let back = object as? Kind else { return "<not Kind>" }
        return back == .first ? "first" : "second"
    })
    center.removeObserver(token)
}
