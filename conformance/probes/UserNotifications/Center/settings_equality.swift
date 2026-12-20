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
func probe_UserNotifications_Center_settings_equality(_ r: Recorder) {
    let result = Box<(Int, [Bool])?>(nil)
    Task.detached {
        let center = UNUserNotificationCenter.current()
        let first = await center.notificationSettings()
        let status = first.authorizationStatus.rawValue
        let second = await center.notificationSettings()
        let checks = [first === second, first == second, first.hash == second.hash]
        result.update { $0 = (status, checks) }
    }
    ProbeRunLoop.run(until: { result.read() != nil }, timeout: 0.5)
    r.record("authorizationStatus", result.read()?.0)
    r.record("identity_equality_hash", result.read()?.1)
}
