// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_strategy_set_get_custom(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.KeyDecodingStrategy) -> String {
        switch strategy {
        case .useDefaultKeys: return "useDefaultKeys"
        case .convertFromSnakeCase: return "convertFromSnakeCase"
        case .custom: return "custom"
        @unknown default: return "unknown"
        }
    }
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .custom { keys in keys[keys.count - 1] }
    r.record("strategy", name(decoder.keyDecodingStrategy))
}
