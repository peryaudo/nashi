// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

// The documented center is usable from any thread. Retain the original object
// for comparison on the worker without requiring the center type to be Sendable.
private struct CenterReference: @unchecked Sendable {
    let value: UNUserNotificationCenter
}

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
func probe_UserNotifications_Center_current_background(_ r: Recorder) {
    let first = CenterReference(value: UNUserNotificationCenter.current())
    let result = Box<[Bool]?>(nil)
    DispatchQueue.global().async {
        let second = UNUserNotificationCenter.current()
        result.update { $0 = [first.value === second, first.value == second] }
    }
    ProbeRunLoop.run(until: { result.read() != nil }, timeout: 0.5)
    r.record("identity_and_equality", result.read())
}
