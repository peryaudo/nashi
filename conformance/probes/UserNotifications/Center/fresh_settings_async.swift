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

private func fields<T: RawRepresentable & Equatable>(_ value: T, cases: [(T, String)]) -> JSONValue where T.RawValue == Int {
    .object(["case": .string(cases.first(where: { $0.0 == value })?.1 ?? "unknown"),
             "rawValue": .integer(Int64(value.rawValue))])
}

private func values(_ settings: UNNotificationSettings) -> [String: JSONValue] {
    let status = fields(settings.authorizationStatus, cases: [(.notDetermined, "notDetermined"), (.denied, "denied"), (.authorized, "authorized"), (.provisional, "provisional"), (.ephemeral, "ephemeral")])
    return [
        "authorizationStatus": status,
        "notificationCenterSetting": fields(settings.notificationCenterSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "lockScreenSetting": fields(settings.lockScreenSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "carPlaySetting": fields(settings.carPlaySetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "alertSetting": fields(settings.alertSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "badgeSetting": fields(settings.badgeSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "soundSetting": fields(settings.soundSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "criticalAlertSetting": fields(settings.criticalAlertSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "announcementSetting": fields(settings.announcementSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "scheduledDeliverySetting": fields(settings.scheduledDeliverySetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "timeSensitiveSetting": fields(settings.timeSensitiveSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "directMessagesSetting": fields(settings.directMessagesSetting, cases: [(.notSupported, "notSupported"), (.disabled, "disabled"), (.enabled, "enabled")]),
        "alertStyle": fields(settings.alertStyle, cases: [(.none, "none"), (.banner, "banner"), (.alert, "alert")]),
        "showPreviewsSetting": fields(settings.showPreviewsSetting, cases: [(.always, "always"), (.whenAuthenticated, "whenAuthenticated"), (.never, "never")]),
        "providesAppNotificationSettings": .bool(settings.providesAppNotificationSettings)
    ]
}

@MainActor
func probe_UserNotifications_Center_fresh_settings_async(_ r: Recorder) {
    let result = Box<[String: JSONValue]?>(nil)
    Task.detached {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        let fields = values(settings)
        result.update { $0 = fields }
    }
    ProbeRunLoop.run(until: { result.read() != nil }, timeout: 0.5)
    r.record("answered", result.read() != nil)
    r.record("authorizationStatus", result.read()?["authorizationStatus"])
    for key in result.read()?.keys.sorted() ?? [] where key != "authorizationStatus" {
        r.record(key, result.read()?[key])
    }
}
