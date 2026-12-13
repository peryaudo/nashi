// SPDX-License-Identifier: Apache-2.0
// Compile probe of Decimal.ParseStrategy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Decimal_ParseStrategy(_ r: Recorder) {
    let type: Any.Type = Decimal.ParseStrategy<Decimal.FormatStyle>.self
    _ = type
    r.record("compiled", true)
}
