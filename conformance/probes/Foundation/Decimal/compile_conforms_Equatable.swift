// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal:Equatable.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_conforms_Equatable(_ r: Recorder) {
    func need<T: Equatable>(_: T.Type) {}
    need(Decimal.self)
    r.record("compiled", true)
}
