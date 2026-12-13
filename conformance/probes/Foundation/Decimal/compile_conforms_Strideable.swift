// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal:Strideable.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_conforms_Strideable(_ r: Recorder) {
    func need<T: Strideable>(_: T.Type) {}
    need(Decimal.self)
    let stride: Decimal.Stride.Type = Decimal.self
    _ = stride
    r.record("compiled", true)
}
