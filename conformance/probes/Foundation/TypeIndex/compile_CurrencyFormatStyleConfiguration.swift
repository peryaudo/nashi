// SPDX-License-Identifier: Apache-2.0
// Compile probe of CurrencyFormatStyleConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_CurrencyFormatStyleConfiguration(_ r: Recorder) {
    let type: Any.Type = CurrencyFormatStyleConfiguration.self
    _ = type
    r.record("compiled", true)
}
