// SPDX-License-Identifier: Apache-2.0
// Compile probe of DescriptiveNumberFormatConfiguration as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DescriptiveNumberFormatConfiguration_other(_ r: Recorder) {
    let type: Any.Type = DescriptiveNumberFormatConfiguration.self
    r.record("isType", type == type)
}
