// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_default_nonConformingFloatDecodingStrategy(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.NonConformingFloatDecodingStrategy) -> String {
        switch strategy {
        case .`throw`: return "throw"
        case .convertFromString(let positive, let negative, let nan): return "convertFromString " + positive + " " + negative + " " + nan
        @unknown default: return "unknown"
        }
    }
    r.record("strategy", name(JSONDecoder().nonConformingFloatDecodingStrategy))
}
