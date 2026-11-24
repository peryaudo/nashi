// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_decode_configuration_provider(_ r: Recorder) {
    struct Scaled: DecodableWithConfiguration {
        var amount: Int
        enum CodingKeys: String, CodingKey {
            case amount
        }
        init(from decoder: any Decoder, configuration: Int) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            amount = try container.decode(Int.self, forKey: .amount) * configuration
        }
    }
    struct Triple: DecodingConfigurationProviding {
        static var decodingConfiguration: Int { 3 }
    }
    let decoder = JSONDecoder()
    let decode: (Scaled.Type, Data, Triple.Type) throws -> Scaled = decoder.decode(_:from:configuration:)
    _ = decode
    r.record("compiled", true)
}
