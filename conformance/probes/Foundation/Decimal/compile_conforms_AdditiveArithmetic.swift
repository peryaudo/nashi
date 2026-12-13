// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal:AdditiveArithmetic.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_conforms_AdditiveArithmetic(_ r: Recorder) {
    func need<T: AdditiveArithmetic>(_: T.Type) {}
    need(Decimal.self)
    r.record("compiled", true)
}
