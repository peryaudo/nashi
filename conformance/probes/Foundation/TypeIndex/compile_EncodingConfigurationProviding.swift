// SPDX-License-Identifier: Apache-2.0
// Compile probe of EncodingConfigurationProviding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_EncodingConfigurationProviding(_ r: Recorder) {
    let type: Any.Type = (any EncodingConfigurationProviding).self
    _ = type
    r.record("compiled", true)
}
