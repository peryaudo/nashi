// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationSound(_ r: Recorder) {
    let _: () -> UNNotificationSound = { UNNotificationSound.default }
    let _: (UNNotificationSoundName) -> UNNotificationSound = { UNNotificationSound(named: $0) }
    let _: () -> UNNotificationSound = { UNNotificationSound.defaultCritical }
    let _: (Float) -> UNNotificationSound = { UNNotificationSound.defaultCriticalSound(withAudioVolume: $0) }
    let _: (UNNotificationSoundName) -> UNNotificationSound = { UNNotificationSound.criticalSoundNamed($0) }
    let _: (UNNotificationSoundName, Float) -> UNNotificationSound = { UNNotificationSound.criticalSoundNamed($0, withAudioVolume: $1) }
    let _: () -> UNNotificationSound = { UNNotificationSound.defaultRingtone }
    let _: (UNNotificationSoundName) -> UNNotificationSound = { UNNotificationSound.ringtoneSoundNamed($0) }
    let _: (NSCoder) -> UNNotificationSound? = { UNNotificationSound(coder: $0) }
    let _: (UNNotificationSound, NSCoder) -> Void = { value, coder in value.encode(with: coder) }
    let _: () -> Bool = { UNNotificationSound.supportsSecureCoding }
    let _: (UNNotificationSound) -> Any = { value in value.copy(with: nil) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNNotificationSound.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNNotificationSound.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNNotificationSound.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationSound.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationSound.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNNotificationSound.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNNotificationSound.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNNotificationSound.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNNotificationSound.self)
    r.record("compiles", true)
}
