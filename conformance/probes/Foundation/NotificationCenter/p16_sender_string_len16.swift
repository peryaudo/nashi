// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p16_sender_string_len16(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p16_sender_string_len16.A")
    let value: String = "aaaaaaaaaaaaaaaa"
    let built: String = String(repeating: "a", count: Int("16")!)
    // Held for the whole probe, so no later conversion can take its address.
    let held: AnyObject = value as AnyObject
    let token = center.addObserver(forName: name, object: held, queue: nil) { _ in log.calls += 1 }
    var counts: [Int] = []
    for object in [held, value, built] as [Any] {
        let before = log.calls
        center.post(name: name, object: object)
        counts.append(log.calls - before)
    }
    r.record("calls_held_constant_built", counts)
    center.removeObserver(token)
    withExtendedLifetime(held) {}
}
