// SPDX-License-Identifier: Apache-2.0
// Compile probe: the conformances api-docs records.
import Foundation
import ProbeKit

private func timeZoneProbeRequiresNameStyleBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
private func timeZoneProbeRequiresNameStyleEquatable<T: Equatable>(_: T.Type) {}
private func timeZoneProbeRequiresNameStyleHashable<T: Hashable>(_: T.Type) {}
private func timeZoneProbeRequiresNameStyleRawRepresentable<T: RawRepresentable>(_: T.Type) {}
private func timeZoneProbeRequiresNameStyleSendable<T: Sendable>(_: T.Type) {}

func probe_Foundation_TimeZone_compile_conformances_NSTimeZone_NameStyle(_ r: Recorder) {
    timeZoneProbeRequiresNameStyleBitwiseCopyable(NSTimeZone.NameStyle.self)
    timeZoneProbeRequiresNameStyleEquatable(NSTimeZone.NameStyle.self)
    timeZoneProbeRequiresNameStyleHashable(NSTimeZone.NameStyle.self)
    timeZoneProbeRequiresNameStyleRawRepresentable(NSTimeZone.NameStyle.self)
    timeZoneProbeRequiresNameStyleSendable(NSTimeZone.NameStyle.self)
    r.record("compiled", true)
}
