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
    let center = UNUserNotificationCenter.current()
    let before = Box<Int?>(nil)
    center.getNotificationSettings { settings in
        before.update { $0 = settings.authorizationStatus.rawValue }
    }
    ProbeRunLoop.run(until: { before.read() != nil }, timeout: 0.2)
    r.record("before", before.read())
    let fresh = before.read() == UNAuthorizationStatus.notDetermined.rawValue
    r.record("attempted", fresh)
    guard fresh else { return }

    let state = Box((returned: false, beforeReturn: Optional<Bool>.none, mainThread: Optional<Bool>.none))
    center.requestAuthorization(options: []) { _, _ in
        state.update {
            $0.beforeReturn = !$0.returned
            $0.mainThread = Thread.isMainThread
        }
    }
    state.update { $0.returned = true }
    ProbeRunLoop.run(until: { state.read().beforeReturn != nil }, timeout: 0.5)
    let value = state.read()
    r.record("answered", value.beforeReturn != nil)
    r.record("beforeReturn", value.beforeReturn)
    r.record("mainThread", value.mainThread)
}
