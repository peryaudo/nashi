// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for pow(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_pow(_ r: Recorder) {
    let f: (Decimal, Int) -> Decimal = pow
    _ = f
    r.record("compiled", true)
}
