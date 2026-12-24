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
func probe_UserNotifications_LocalNotifications_pending_returned_objects(_ r: Recorder) {
    let center = UNUserNotificationCenter.current()
    recordStatus(r, center)
    clean(center)
    defer { clean(center) }
    let content = UNMutableNotificationContent()
    content.title = "before"
    content.userInfo = ["whole": 5, "list": ["x"], "bytes": Data([9]), "moment": Date(timeIntervalSince1970: 5000)]
    let made = UNNotificationRequest(identifier: "kept", content: content, trigger: later(300))
    add(r, "add", center, made)
    content.title = "after"
    let found = Box<[String: JSONValue]?>(nil)
    center.getPendingNotificationRequests { requests in
        var values: [String: JSONValue] = [:]
        if let item = requests.first {
            let info = item.content.userInfo
            values["title"] = .string(item.content.title)
            values["contentIsMutableClass"] = .bool(item.content is UNMutableNotificationContent)
            values["triggerIsInterval"] = .bool(item.trigger is UNTimeIntervalNotificationTrigger)
            values["whole"] = .integer(Int64((info["whole"] as? Int) ?? -1))
            values["list"] = .array(((info["list"] as? [String]) ?? []).map { JSONValue.string($0) })
            values["bytes"] = .string((info["bytes"] as? Data)?.base64EncodedString() ?? "not data")
            values["moment"] = .number((info["moment"] as? Date)?.timeIntervalSince1970 ?? -1)
        }
        let result = values
        found.update { $0 = result }
    }
    ProbeRunLoop.run(until: { found.read() != nil }, timeout: 0.2)
    for key in ["title", "contentIsMutableClass", "triggerIsInterval", "whole", "list", "bytes", "moment"] {
        r.record(key, found.read()?[key])
    }
}
