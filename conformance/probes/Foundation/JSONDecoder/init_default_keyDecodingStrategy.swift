// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_default_keyDecodingStrategy(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.KeyDecodingStrategy) -> String {
        switch strategy {
        case .useDefaultKeys: return "useDefaultKeys"
        case .convertFromSnakeCase: return "convertFromSnakeCase"
        case .custom: return "custom"
        @unknown default: return "unknown"
        }
    }
    r.record("strategy", name(JSONDecoder().keyDecodingStrategy))
}
