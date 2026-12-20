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
func probe_UserNotifications_Center_handler_timing(_ r: Recorder) {
    let state = Box((returned: false, beforeReturn: Optional<Bool>.none, mainThread: Optional<Bool>.none))
    UNUserNotificationCenter.current().getNotificationSettings { _ in
        state.update {
            $0.beforeReturn = !$0.returned
            $0.mainThread = Thread.isMainThread
        }
    }
    state.update { $0.returned = true }
    ProbeRunLoop.run(until: { state.read().beforeReturn != nil }, timeout: 0.5)
    let value = state.read()
    r.record("beforeReturn", value.beforeReturn)
    r.record("mainThread", value.mainThread)
}
