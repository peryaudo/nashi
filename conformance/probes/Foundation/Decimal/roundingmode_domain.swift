// SPDX-License-Identifier: Apache-2.0
// rawValue and description of every rounding mode (U12).
import Foundation
import ProbeKit

private let modes: [(String, NSDecimalNumber.RoundingMode)] = [("plain", .plain), ("down", .down), ("up", .up), ("bankers", .bankers)]

func probe_Foundation_Decimal_roundingmode_domain(_ r: Recorder) {
    for (label, mode) in modes {
        r.record(label + "_raw", Int(mode.rawValue))
        r.record(label + "_description", String(describing: mode))
    }
}
