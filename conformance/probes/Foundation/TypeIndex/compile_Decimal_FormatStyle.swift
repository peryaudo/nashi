// SPDX-License-Identifier: Apache-2.0
// Compile probe of Decimal.FormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Decimal_FormatStyle(_ r: Recorder) {
    let type: Any.Type = Decimal.FormatStyle.self
    _ = type
    r.record("compiled", true)
}
