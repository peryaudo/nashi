// SPDX-License-Identifier: Apache-2.0
// Compile probe: the conformances api-docs records.
import Foundation
import ProbeKit

private func timeZoneProbeRequiresNSTimeZoneCVarArg<T: CVarArg>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneEquatable<T: Equatable>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneHashable<T: Hashable>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneNSCoding<T: NSCoding>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneNSCopying<T: NSCopying>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
private func timeZoneProbeRequiresNSTimeZoneSendable<T: Sendable>(_: T.Type) {}

func probe_Foundation_TimeZone_compile_conformances_NSTimeZone(_ r: Recorder) {
    timeZoneProbeRequiresNSTimeZoneCVarArg(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneCustomDebugStringConvertible(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneCustomStringConvertible(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneEquatable(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneHashable(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneNSCoding(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneNSCopying(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneNSObjectProtocol(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneNSSecureCoding(NSTimeZone.self)
    timeZoneProbeRequiresNSTimeZoneSendable(NSTimeZone.self)
    r.record("compiled", true)
}
