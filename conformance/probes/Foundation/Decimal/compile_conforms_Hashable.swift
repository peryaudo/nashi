// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal:Hashable.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_conforms_Hashable(_ r: Recorder) {
    func need<T: Hashable>(_: T.Type) {}
    need(Decimal.self)
    r.record("compiled", true)
}
