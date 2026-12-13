// SPDX-License-Identifier: Apache-2.0
// Compile probe of CodableConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_CodableConfiguration(_ r: Recorder) {
    func check<T, C>(_ type: CodableConfiguration<T, C>.Type) where T: DecodableWithConfiguration, T: EncodableWithConfiguration, C: DecodingConfigurationProviding, C: EncodingConfigurationProviding, T.DecodingConfiguration == C.DecodingConfiguration, T.EncodingConfiguration == C.EncodingConfiguration {}
    _ = check
    r.record("compiled", true)
}
