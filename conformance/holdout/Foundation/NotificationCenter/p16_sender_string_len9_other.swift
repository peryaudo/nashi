// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p16_sender_string_len9_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p16_sender_string_len9_other.A")
    let value: String = "zzzzzzzzz"
    let built: String = String(repeating: "z", count: Int("9")!)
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
