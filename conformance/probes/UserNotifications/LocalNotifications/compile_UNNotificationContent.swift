// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationContent(_ r: Recorder) {
    let _: (UNNotificationContent) -> String = { value in value.title }
    let _: (UNNotificationContent) -> String = { value in value.subtitle }
    let _: (UNNotificationContent) -> String = { value in value.body }
    let _: (UNNotificationContent) -> NSNumber? = { value in value.badge }
    let _: (UNNotificationContent) -> UNNotificationSound? = { value in value.sound }
    let _: (UNNotificationContent) -> String = { value in value.categoryIdentifier }
    let _: (UNNotificationContent) -> String = { value in value.threadIdentifier }
    let _: (UNNotificationContent) -> String = { value in value.launchImageName }
    let _: (UNNotificationContent) -> String? = { value in value.targetContentIdentifier }
    let _: (UNNotificationContent) -> Double = { value in value.relevanceScore }
    let _: (UNNotificationContent) -> String? = { value in value.filterCriteria }
    let _: (UNNotificationContent) -> String = { value in value.summaryArgument }
    let _: (UNNotificationContent) -> Int = { value in value.summaryArgumentCount }
    let _: (NSCoder) -> UNNotificationContent? = { UNNotificationContent(coder: $0) }
    let _: (UNNotificationContent, NSCoder) -> Void = { value, coder in value.encode(with: coder) }
    let _: () -> Bool = { UNNotificationContent.supportsSecureCoding }
    let _: (UNNotificationContent) -> Any = { value in value.copy(with: nil) }
    let _: (UNNotificationContent) -> Any = { value in value.mutableCopy(with: nil) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNNotificationContent.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNNotificationContent.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNNotificationContent.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationContent.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationContent.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNNotificationContent.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNNotificationContent.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNNotificationContent.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNNotificationContent.self)
    func requireNSMutableCopying<T: NSMutableCopying>(_: T.Type) {}
    requireNSMutableCopying(UNNotificationContent.self)
    r.record("compiles", true)
}
