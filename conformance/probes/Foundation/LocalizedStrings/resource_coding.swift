// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct EncodedResourceFields: Decodable {
    struct DefaultValue: Decodable {
        let key: String
    }

    let key: String
    let defaultValue: DefaultValue
    let table: String?
    let locale: Locale
    let bundleURL: URL?
}

func probe_Foundation_LocalizedStrings_resource_coding(_ r: Recorder) {
    let value = LocalizedStringResource("k", defaultValue: "D", table: "T", locale: Locale(identifier: "en"))
    do {
        let data = try JSONEncoder().encode(value)
        let decoder = JSONDecoder()
        let fields = try decoder.decode(EncodedResourceFields.self, from: data)
        r.record("key", fields.key)
        r.record("defaultValueKey", fields.defaultValue.key)
        r.record("table", fields.table)
        r.record("localeIdentifier", fields.locale.identifier)
        r.record("bundleURLMatchesMain", fields.bundleURL == Bundle.main.bundleURL)
        r.record("equalAfterDecoding", try decoder.decode(LocalizedStringResource.self, from: data) == value)
    } catch {
        r.record("codingFailed", true)
    }
}
