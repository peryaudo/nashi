// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_localization_empty_value_coding(_ r: Recorder) {
    let value = String.LocalizationValue("")
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    do {
        let data = try encoder.encode(value)
        r.record("json", String(decoding: data, as: UTF8.self))
        r.record("equalAfterDecoding", try JSONDecoder().decode(String.LocalizationValue.self, from: data) == value)
    } catch {
        r.record("codingFailed", true)
    }
}
