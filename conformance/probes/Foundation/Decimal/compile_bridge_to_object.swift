// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal._bridgeToObjectiveC().
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_bridge_to_object(_ r: Recorder) {
    let f: (Decimal) -> NSDecimalNumber = { $0 as NSDecimalNumber }
    _ = f
    r.record("compiled", true)
}
