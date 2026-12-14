// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_coding(_ r: Recorder) {
    let value = LocalizedStringResource("k", defaultValue: "D", table: "T", locale: Locale(identifier: "en"))
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    do {
        let data = try encoder.encode(value)
        r.record("json", String(decoding: data, as: UTF8.self))
        r.record("equalAfterDecoding", try JSONDecoder().decode(LocalizedStringResource.self, from: data) == value)
    } catch {
        r.record("codingFailed", true)
    }
}
