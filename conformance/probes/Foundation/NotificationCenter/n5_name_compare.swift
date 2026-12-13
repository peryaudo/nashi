// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_n5_name_compare(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let literal = "probe.NotificationCenter.n5_name_compare.ab"
    var tail = "b"
    tail = String(tail.reversed())
    let built = "probe.NotificationCenter.n5_name_compare.a" + tail
    let decoded = String(decoding: Array(literal.utf8), as: UTF8.self)
    let bridged = (literal as NSString) as String
    let token = center.addObserver(forName: Notification.Name(literal), object: nil, queue: nil) { _ in log.calls += 1 }
    var counts: [Int] = []
    for text in [literal, built, decoded, bridged] {
        let before = log.calls
        center.post(name: Notification.Name(text), object: nil)
        counts.append(log.calls - before)
    }
    r.record("calls_literal_built_decoded_bridged", counts)
    center.removeObserver(token)
}
