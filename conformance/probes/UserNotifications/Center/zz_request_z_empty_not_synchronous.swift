// SPDX-License-Identifier: Apache-2.0
// Whether an empty authorization request returns without waiting for its handler: the handler waits for a gate that only the caller opens after the call returns.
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
func probe_UserNotifications_Center_zz_request_z_empty_not_synchronous(_ r: Recorder) {
    // No authorization status is read or recorded: it belongs to the device, not to this behavior.
    let gateOpened = Box<Bool?>(nil)
    let gate = DispatchSemaphore(value: 0)
    let done = DispatchSemaphore(value: 0)
    UNUserNotificationCenter.current().requestAuthorization(options: []) { _, _ in
        // The bound is reached only while the call has not returned.
        let opened = gate.wait(timeout: .now() + 3) == .success
        gateOpened.update { $0 = opened }
        done.signal()
    }
    gate.signal()
    let finished = done.wait(timeout: .now() + 4) == .success
    r.record("handler_finished", finished)
    r.record("gate_opened_after_return", gateOpened.read().map { $0 ? "yes" : "no" } ?? "none")
}
