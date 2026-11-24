// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_formatted_payload_is_same_formatter(_ r: Recorder) {
    let formatter = DateFormatter()
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .formatted(formatter)
    var same = false
    if case JSONDecoder.DateDecodingStrategy.formatted(let stored) = decoder.dateDecodingStrategy {
        same = stored === formatter
    }
    r.record("same", same)
}
