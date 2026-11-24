// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_data_strategy_set_get_custom(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.DataDecodingStrategy) -> String {
        switch strategy {
        case .deferredToData: return "deferredToData"
        case .base64: return "base64"
        case .custom: return "custom"
        @unknown default: return "unknown"
        }
    }
    let decoder = JSONDecoder()
    decoder.dataDecodingStrategy = .custom { _ in Data() }
    r.record("strategy", name(decoder.dataDecodingStrategy))
}
