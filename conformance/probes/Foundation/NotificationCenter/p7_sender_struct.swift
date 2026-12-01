// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p7_sender_struct(_ r: Recorder) {
    struct Point {
        let x: Int
    }
    final class Log: @unchecked Sendable {
        var calls = 0
        var objects: [Any?] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p7_sender_struct.A")
    let value: Point = Point(x: 3)
    let equal: Point = Point(x: 3)
    let different: Point = Point(x: 4)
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
        guard let back = object as? Point else { return "<not Point>" }
        return "Point(\(back.x))"
    })
    center.removeObserver(token)
}
