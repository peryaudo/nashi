// SPDX-License-Identifier: Apache-2.0
// Compile probe of DecodingConfigurationProviding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DecodingConfigurationProviding(_ r: Recorder) {
    let type: Any.Type = (any DecodingConfigurationProviding).self
    _ = type
    r.record("compiled", true)
}
