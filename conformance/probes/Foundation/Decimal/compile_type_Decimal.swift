// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_type_Decimal(_ r: Recorder) {
    let type: Decimal.Type = Decimal.self
    _ = type
    r.record("compiled", true)
}
