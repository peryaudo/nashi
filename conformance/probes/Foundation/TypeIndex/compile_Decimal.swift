// SPDX-License-Identifier: Apache-2.0
// Compile probe of Decimal: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Decimal(_ r: Recorder) {
    let type: Any.Type = Decimal.self
    _ = type
    r.record("compiled", true)
}
