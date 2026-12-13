// SPDX-License-Identifier: Apache-2.0
// Compile probe of DescriptiveNumberFormatConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DescriptiveNumberFormatConfiguration(_ r: Recorder) {
    let type: Any.Type = DescriptiveNumberFormatConfiguration.self
    _ = type
    r.record("compiled", true)
}
