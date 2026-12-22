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
func probe_UserNotifications_Center_zz_request_z_empty_timing(_ r: Recorder) {
    // No authorization status is read or recorded: it belongs to the device, not to this behavior.
    let state = Box((answered: false, mainThread: Optional<Bool>.none))
    UNUserNotificationCenter.current().requestAuthorization(options: []) { _, _ in
        state.update {
            $0.answered = true
            $0.mainThread = Thread.isMainThread
        }
    }
    ProbeRunLoop.run(until: { state.read().answered }, timeout: 0.5)
    let value = state.read()
    r.record("answered", value.answered)
    r.record("mainThread", value.mainThread)
}
