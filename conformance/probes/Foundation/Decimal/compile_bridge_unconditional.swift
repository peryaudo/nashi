// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal._unconditionallyBridgeFromObjectiveC(_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_bridge_unconditional(_ r: Recorder) {
    let f: (NSDecimalNumber) -> Decimal = { $0 as Decimal }
    _ = f
    r.record("compiled", true)
}
