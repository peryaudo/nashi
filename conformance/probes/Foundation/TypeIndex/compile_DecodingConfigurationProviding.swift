// SPDX-License-Identifier: Apache-2.0
// Compile probe of DecodingConfigurationProviding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DecodingConfigurationProviding(_ r: Recorder) {
    func check<T: DecodingConfigurationProviding>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
