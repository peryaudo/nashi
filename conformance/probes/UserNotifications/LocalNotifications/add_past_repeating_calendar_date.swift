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

private struct Call: Sendable {
    var identifier: String
    var title: String
    var body: String
    var trigger: String
    var offset: Double
    var mainThread: Bool
}

private final class Watcher: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    let options: UNNotificationPresentationOptions
    let started = Date()
    let calls = Box<[Call]>([])
    let pendingDuringCall = Box<[String]?>(nil)

    init(_ options: UNNotificationPresentationOptions) { self.options = options }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let request = notification.request
        let call = Call(identifier: request.identifier, title: request.content.title, body: request.content.body,
                        trigger: request.trigger.map { $0 is UNTimeIntervalNotificationTrigger ? "interval" : ($0 is UNCalendarNotificationTrigger ? "calendar" : "other") } ?? "none",
                        offset: notification.date.timeIntervalSince(started), mainThread: Thread.isMainThread)
        let seen = pendingDuringCall
        center.getPendingNotificationRequests { requests in
            let identifiers = requests.map { $0.identifier }
            seen.update { $0 = identifiers }
        }
        calls.update { $0.append(call) }
        completionHandler(options)
    }
}

private final class Silent: NSObject, UNUserNotificationCenterDelegate {}

@MainActor
private func settle(_ watcher: Watcher) {
    ProbeRunLoop.run(until: { !watcher.calls.read().isEmpty }, timeout: 0.35)
    ProbeRunLoop.run(for: 0.1)
}

private func gregorian(_ zone: String = "UTC") -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US_POSIX")
    calendar.timeZone = TimeZone(identifier: zone)!
    return calendar
}

private func components(year: Int? = nil, month: Int? = nil, day: Int? = nil, hour: Int? = nil,
                        minute: Int? = nil, second: Int? = nil, nanosecond: Int? = nil, weekday: Int? = nil) -> DateComponents {
    var value = DateComponents()
    value.calendar = gregorian()
    value.timeZone = TimeZone(identifier: "UTC")
    value.year = year
    value.month = month
    value.day = day
    value.hour = hour
    value.minute = minute
    value.second = second
    value.nanosecond = nanosecond
    value.weekday = weekday
    return value
}

private func fields(_ date: Date) -> DateComponents {
    gregorian().dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond, .weekday], from: date)
}

@MainActor
func probe_UserNotifications_LocalNotifications_add_past_repeating_calendar_date(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    clean(center)
    defer {
        center.delegate = nil
        clean(center)
    }
    let watcher = Watcher([.list])
    center.delegate = watcher
    let parts = components(year: 2003, month: 4, day: 5, hour: 6, minute: 7)
    let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
    r.record("nextIsNil", trigger.nextTriggerDate() == nil)
    add(r, "add", center, request("elapsed", "t", trigger))
    r.record("pending", pending(center))
    ProbeRunLoop.run(for: 0.3)
    r.record("calls", watcher.calls.read().count)
    r.record("delivered", delivered(center))
}
