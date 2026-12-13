// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(signOf:magnitudeOf:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_signOf_magnitudeOf(_ r: Recorder) {
    let f: (Decimal, Decimal) -> Decimal = Decimal.init(signOf:magnitudeOf:)
    _ = f
    r.record("compiled", true)
}
