// SPDX-License-Identifier: Apache-2.0
// Compile probe: a switch over the named cases of NSDecimalNumber.RoundingMode with @unknown default.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_enum_RoundingMode_switch_unknown_default(_ r: Recorder) {
    let all: [NSDecimalNumber.RoundingMode] = [.plain, .down, .up, .bankers]
    var names: [String] = []
    for value in all {
        switch value {
        case .plain: names.append("plain")
        case .down: names.append("down")
        case .up: names.append("up")
        case .bankers: names.append("bankers")
        @unknown default: names.append("unknown")
        }
    }
    r.record("names", names)
}
