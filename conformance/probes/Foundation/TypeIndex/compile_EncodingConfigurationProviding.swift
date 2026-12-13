// SPDX-License-Identifier: Apache-2.0
// Compile probe of EncodingConfigurationProviding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_EncodingConfigurationProviding(_ r: Recorder) {
    func check<T: EncodingConfigurationProviding>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
