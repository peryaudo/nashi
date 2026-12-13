// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.*=(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_operator_multiply_assign(_ r: Recorder) {
    let f: (inout Decimal, Decimal) -> Void = (*=)
    _ = f
    r.record("compiled", true)
}
