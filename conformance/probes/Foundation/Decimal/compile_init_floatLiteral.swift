// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(floatLiteral:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_floatLiteral(_ r: Recorder) {
    let f: (Double) -> Decimal = Decimal.init(floatLiteral:)
    _ = f
    r.record("compiled", true)
}
