// SPDX-License-Identifier: Apache-2.0
// Compile probe: the conformances api-docs records.
import Foundation
import ProbeKit

private func timeZoneProbeRequiresTimeZoneCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneCustomReflectable<T: CustomReflectable>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneDecodable<T: Decodable>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneEncodable<T: Encodable>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneEquatable<T: Equatable>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneHashable<T: Hashable>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneReferenceConvertible<T: ReferenceConvertible>(_: T.Type) {}
private func timeZoneProbeRequiresTimeZoneSendable<T: Sendable>(_: T.Type) {}

func probe_Foundation_TimeZone_compile_conformances_TimeZone(_ r: Recorder) {
    timeZoneProbeRequiresTimeZoneCustomDebugStringConvertible(TimeZone.self)
    timeZoneProbeRequiresTimeZoneCustomReflectable(TimeZone.self)
    timeZoneProbeRequiresTimeZoneCustomStringConvertible(TimeZone.self)
    timeZoneProbeRequiresTimeZoneDecodable(TimeZone.self)
    timeZoneProbeRequiresTimeZoneEncodable(TimeZone.self)
    timeZoneProbeRequiresTimeZoneEquatable(TimeZone.self)
    timeZoneProbeRequiresTimeZoneHashable(TimeZone.self)
    timeZoneProbeRequiresTimeZoneReferenceConvertible(TimeZone.self)
    timeZoneProbeRequiresTimeZoneSendable(TimeZone.self)
    r.record("compiled", true)
}
