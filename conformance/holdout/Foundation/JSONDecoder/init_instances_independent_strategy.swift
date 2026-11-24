// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_instances_independent_strategy(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.KeyDecodingStrategy) -> String {
        switch strategy {
        case .useDefaultKeys: return "useDefaultKeys"
        case .convertFromSnakeCase: return "convertFromSnakeCase"
        case .custom: return "custom"
        @unknown default: return "unknown"
        }
    }
    let first = JSONDecoder()
    let second = JSONDecoder()
    second.keyDecodingStrategy = .convertFromSnakeCase
    r.record("first", name(first.keyDecodingStrategy))
    r.record("second", name(second.keyDecodingStrategy))
}
