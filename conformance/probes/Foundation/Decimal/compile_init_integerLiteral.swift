// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(integerLiteral:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_integerLiteral(_ r: Recorder) {
    let f: (Int) -> Decimal = Decimal.init(integerLiteral:)
    _ = f
    r.record("compiled", true)
}
