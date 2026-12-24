// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationSoundName(_ r: Recorder) {
    let _: (String) -> UNNotificationSoundName = { UNNotificationSoundName($0) }
    let _: (String) -> UNNotificationSoundName = { UNNotificationSoundName(rawValue: $0) }
    let _: (UNNotificationSoundName) -> String = { value in value.rawValue }
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationSoundName.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationSoundName.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNNotificationSoundName.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNNotificationSoundName.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNNotificationSoundName.self)
    r.record("compiles", true)
}
