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
func probe_UserNotifications_LocalNotifications_bygone_year_schedule_attempt(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    recordStatus(r, center)
    clean(center)
    defer { clean(center) }
    let parts = components(year: 1987, month: 6, day: 5)
    add(r, "add", center, request("bygone", "t", UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)))
    r.record("listed", pending(center))
    add(r, "direct", center, request("direct", "t", nil))
    r.record("afterDirect", pending(center))
}
