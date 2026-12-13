// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal._conditionallyBridgeFromObjectiveC(_:result:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_bridge_conditional(_ r: Recorder) {
    let f: (Any) -> Decimal? = { $0 as? Decimal }
    _ = f
    r.record("compiled", true)
}
