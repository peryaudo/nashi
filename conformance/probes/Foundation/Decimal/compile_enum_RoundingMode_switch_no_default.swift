// SPDX-License-Identifier: Apache-2.0
// Compile probe: a switch over the named cases of NSDecimalNumber.RoundingMode with `@unknown case _` and no default.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_enum_RoundingMode_switch_no_default(_ r: Recorder) {
    let all: [NSDecimalNumber.RoundingMode] = [.plain, .down, .up, .bankers]
    var names: [String] = []
    for value in all {
        switch value {
        case .plain: names.append("plain")
        case .down: names.append("down")
        case .up: names.append("up")
        case .bankers: names.append("bankers")
        @unknown case _: names.append("unknown")
        }
    }
    r.record("names", names)
}
