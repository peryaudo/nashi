// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class Box<Value: Sendable>: @unchecked Sendable {
    private let lock = ProbeLock()
    private var value: Value

    init(_ value: Value) { self.value = value }

    func update(_ body: (inout Value) -> Void) {
        lock.lock()
        defer { lock.unlock() }
        body(&value)
    }

    func read() -> Value {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}

@MainActor
func probe_UserNotifications_Center_queued_reply_sequence(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    let order = Box<[Int]>([])
    for number in 0..<2 {
        center.getNotificationSettings { _ in
            order.update { $0.append(number) }
        }
    }
    ProbeRunLoop.run(until: { order.read().count == 2 }, timeout: 0.5)
    r.record("order", order.read())
}
