// SPDX-License-Identifier: Apache-2.0
// U46: a switch over TimeZone.NameStyle that lists the six cases, has no `default` keyword and
// ends with `@unknown case _`. Without that last case the oracle's compiler rejects the switch.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_switch_NameStyle_without_default(_ r: Recorder) {
    func name(_ style: TimeZone.NameStyle) -> String {
        switch style {
        case .standard: return "standard"
        case .shortStandard: return "shortStandard"
        case .daylightSaving: return "daylightSaving"
        case .shortDaylightSaving: return "shortDaylightSaving"
        case .generic: return "generic"
        case .shortGeneric: return "shortGeneric"
        @unknown case _: return "unknown"
        }
    }
    _ = name(.standard)
    r.record("compiled", true)
}
