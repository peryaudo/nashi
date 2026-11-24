// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_float_strategy_set_get_throw(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.NonConformingFloatDecodingStrategy) -> String {
        switch strategy {
        case .`throw`: return "throw"
        case .convertFromString(let positive, let negative, let nan): return "convertFromString " + positive + " " + negative + " " + nan
        @unknown default: return "unknown"
        }
    }
    let decoder = JSONDecoder()
    decoder.nonConformingFloatDecodingStrategy = .convertFromString(positiveInfinity: "a", negativeInfinity: "b", nan: "c")
    decoder.nonConformingFloatDecodingStrategy = .throw
    r.record("strategy", name(decoder.nonConformingFloatDecodingStrategy))
}
