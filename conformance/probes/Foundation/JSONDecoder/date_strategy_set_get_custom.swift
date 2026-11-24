// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_strategy_set_get_custom(_ r: Recorder) {
    func name(_ strategy: JSONDecoder.DateDecodingStrategy) -> String {
        switch strategy {
        case .deferredToDate: return "deferredToDate"
        case .secondsSince1970: return "secondsSince1970"
        case .millisecondsSince1970: return "millisecondsSince1970"
        case .iso8601: return "iso8601"
        case .formatted(_): return "formatted"
        case .custom: return "custom"
        @unknown default: return "unknown"
        }
    }
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { _ in Date(timeIntervalSince1970: 0) }
    r.record("strategy", name(decoder.dateDecodingStrategy))
}
