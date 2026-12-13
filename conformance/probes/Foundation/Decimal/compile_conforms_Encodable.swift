// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal:Encodable.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_conforms_Encodable(_ r: Recorder) {
    func need<T: Encodable>(_: T.Type) {}
    need(Decimal.self)
    r.record("compiled", true)
}
