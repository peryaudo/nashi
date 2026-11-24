// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_plist_shape_relative_with_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y/z") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../e?k", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .xml
    guard let data = try? encoder.encode([u]), let any = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) else {
        r.record("encoded", false)
        return
    }
    let first = (any as? [Any])?.first
    let table = first as? [String: Any]
    r.record("elementIsString", first is String)
    r.record("keys", table?.keys.sorted())
    r.record("relative", table?["relative"] as? String)
    r.record("baseKeys", (table?["base"] as? [String: Any])?.keys.sorted())
    r.record("baseRelative", (table?["base"] as? [String: Any])?["relative"] as? String)
}
