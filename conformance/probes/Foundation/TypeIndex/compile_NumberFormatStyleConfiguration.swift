// SPDX-License-Identifier: Apache-2.0
// Compile probe of NumberFormatStyleConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NumberFormatStyleConfiguration(_ r: Recorder) {
    let type: Any.Type = NumberFormatStyleConfiguration.self
    _ = type
    r.record("compiled", true)
}
