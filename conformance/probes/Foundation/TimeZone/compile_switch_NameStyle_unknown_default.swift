// SPDX-License-Identifier: Apache-2.0
// U46: a switch over NSTimeZone.NameStyle that lists the six cases and has only @unknown default.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_switch_NameStyle_unknown_default(_ r: Recorder) {
    func name(_ style: NSTimeZone.NameStyle) -> String {
        switch style {
        case .standard: return "standard"
        case .shortStandard: return "shortStandard"
        case .daylightSaving: return "daylightSaving"
        case .shortDaylightSaving: return "shortDaylightSaving"
        case .generic: return "generic"
        case .shortGeneric: return "shortGeneric"
        @unknown default: return "unknown"
        }
    }
    _ = name(.standard)
    r.record("compiled", true)
}
