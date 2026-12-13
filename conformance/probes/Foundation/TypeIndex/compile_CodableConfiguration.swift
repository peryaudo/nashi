// SPDX-License-Identifier: Apache-2.0
// Compile probe of CodableConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

private struct ProbeConfig: DecodingConfigurationProviding, EncodingConfigurationProviding {
    static let decodingConfiguration: Int = 0
    static let encodingConfiguration: Int = 0
}

private struct ProbeValue: CodableWithConfiguration {
    typealias DecodingConfiguration = Int
    typealias EncodingConfiguration = Int
    init(from decoder: any Decoder, configuration: Int) throws {}
    func encode(to encoder: any Encoder, configuration: Int) throws {}
}

func probe_Foundation_TypeIndex_compile_CodableConfiguration(_ r: Recorder) {
    let type: Any.Type = CodableConfiguration<ProbeValue, ProbeConfig>.self
    _ = type
    r.record("compiled", true)
}
