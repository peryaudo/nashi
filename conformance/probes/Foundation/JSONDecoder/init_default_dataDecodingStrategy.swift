// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_default_dataDecodingStrategy(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.DataDecodingStrategy) -> String {
        switch strategy {
        case .deferredToData: return "deferredToData"
        case .base64: return "base64"
        case .custom: return "custom"
        @unknown default: return "unknown"
        }
    }
    r.record("strategy", name(JSONDecoder().dataDecodingStrategy))
}
