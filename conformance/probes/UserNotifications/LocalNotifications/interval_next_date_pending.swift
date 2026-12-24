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
func probe_UserNotifications_LocalNotifications_interval_next_date_pending(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    recordStatus(r, center)
    clean(center)
    defer { clean(center) }
    let before = Date()
    add(r, "once", center, request("once", "t", later(100)))
    add(r, "again", center, request("again", "t", UNTimeIntervalNotificationTrigger(timeInterval: 200, repeats: true)))
    ProbeRunLoop.run(for: 0.2)
    let found = Box<[String: [Bool?]]?>(nil)
    center.getPendingNotificationRequests { requests in
        var values: [String: [Bool?]] = [:]
        for item in requests {
            let trigger = item.trigger as? UNTimeIntervalNotificationTrigger
            let first = trigger?.nextTriggerDate()
            let expected: Double = item.identifier == "once" ? 100 : 200
            values[item.identifier] = [first == nil, first.map { abs($0.timeIntervalSince(before) - expected) < 1 },
                                       first == trigger?.nextTriggerDate()]
        }
        let result = values
        found.update { $0 = result }
    }
    ProbeRunLoop.run(until: { found.read() != nil }, timeout: 0.2)
    r.record("once", found.read()?["once"])
    r.record("again", found.read()?["again"])
}
