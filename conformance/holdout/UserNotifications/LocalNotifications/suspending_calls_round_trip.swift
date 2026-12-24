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
private func recordStatus(_ r: Recorder, _ center: UNUserNotificationCenter) {
    let status = Box<Int?>(nil)
    center.getNotificationSettings { settings in
        status.update { $0 = settings.authorizationStatus.rawValue }
    }
    ProbeRunLoop.run(until: { status.read() != nil }, timeout: 0.2)
    r.record("status", status.read())
}

@MainActor
private func pending(_ center: UNUserNotificationCenter) -> [String]? {
    let result = Box<[String]?>(nil)
    center.getPendingNotificationRequests { requests in
        let identifiers = requests.map { $0.identifier }
        result.update { $0 = identifiers }
    }
    ProbeRunLoop.run(until: { result.read() != nil }, timeout: 0.2)
    return result.read()
}

@MainActor
private func delivered(_ center: UNUserNotificationCenter) -> [[String]]? {
    let result = Box<[[String]]?>(nil)
    center.getDeliveredNotifications { notifications in
        let items = notifications.map { [$0.request.identifier, $0.request.content.title] }
        result.update { $0 = items }
    }
    ProbeRunLoop.run(until: { result.read() != nil }, timeout: 0.2)
    return result.read()
}

@MainActor
private func clean(_ center: UNUserNotificationCenter) {
    center.removeAllPendingNotificationRequests()
    center.removeAllDeliveredNotifications()
    _ = pending(center)
}

@MainActor
private func add(_ r: Recorder, _ key: String, _ center: UNUserNotificationCenter, _ request: UNNotificationRequest) {
    let result = Box<(answered: Bool, domain: String?, code: Int?)>((false, nil, nil))
    center.add(request) { error in
        let failure = error.map { $0 as NSError }
        let domain = failure?.domain
        let code = failure?.code
        result.update { $0 = (true, domain, code) }
    }
    ProbeRunLoop.run(until: { result.read().answered }, timeout: 0.2)
    r.record(key + "_answered", result.read().answered)
    r.record(key + "_errorDomain", result.read().domain)
    r.record(key + "_errorCode", result.read().code)
}

private func request(_ identifier: String, _ title: String, _ trigger: UNNotificationTrigger?) -> UNNotificationRequest {
    let content = UNMutableNotificationContent()
    content.title = title
    return UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
}

private func later(_ seconds: TimeInterval) -> UNTimeIntervalNotificationTrigger {
    UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
}

@MainActor
func probe_UserNotifications_LocalNotifications_suspending_calls_round_trip(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    recordStatus(r, center)
    clean(center)
    defer { clean(center) }
    let result = Box<(done: Bool, before: [String], after: [String], shown: Int)>((false, [], [], -1))
    Task.detached {
        let center = UNUserNotificationCenter.current()
        try? await center.add(request("suspended", "t", later(700)))
        let before = await center.pendingNotificationRequests().map { $0.identifier }
        center.removePendingNotificationRequests(withIdentifiers: ["suspended"])
        let after = await center.pendingNotificationRequests().map { $0.identifier }
        let shown = await center.deliveredNotifications().count
        result.update { $0 = (true, before, after, shown) }
    }
    ProbeRunLoop.run(until: { result.read().done }, timeout: 0.5)
    r.record("done", result.read().done)
    r.record("before", result.read().before)
    r.record("after", result.read().after)
    r.record("shown", result.read().shown)
}
