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
func probe_UserNotifications_Center_zz_request_async(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    let before = Box<Int?>(nil)
    center.getNotificationSettings { settings in
        before.update { $0 = settings.authorizationStatus.rawValue }
    }
    ProbeRunLoop.run(until: { before.read() != nil }, timeout: 0.2)
    r.record("before", before.read())
    let answer = Box<(Bool?, String?, Int?)?>(nil)
    Task.detached {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            answer.update { $0 = (granted, nil, nil) }
        } catch {
            let error = error as NSError
            answer.update { $0 = (nil, error.domain, error.code) }
        }
    }
    ProbeRunLoop.run(for: 0.1)
    let after = Box<Int?>(nil)
    center.getNotificationSettings { settings in
        after.update { $0 = settings.authorizationStatus.rawValue }
    }
    ProbeRunLoop.run(for: 0.5)
    let value = answer.read()
    r.record("answered", value != nil)
    r.record("granted", value?.0)
    r.record("errorDomain", value?.1)
    r.record("errorCode", value?.2)
    r.record("settingsAnswered", after.read() != nil)
    r.record("status", after.read())
}
