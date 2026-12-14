// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u21_bridge_surrogate_trailing_only(_ r: Recorder) {
    let object = NSMutableAttributedString(string: "🙂")
    let key = NSAttributedString.Key("NSLanguage")
    let first: String? = nil
    let second: String? = "ja"
    if let first { object.addAttribute(key, value: first, range: NSRange(location: 0, length: 1)) }
    if let second { object.addAttribute(key, value: second, range: NSRange(location: 1, length: 1)) }
    let value = AttributedString(object)
    r.record("scalars", value.unicodeScalars.map { $0.value })
    r.record("language", value.languageIdentifier)
    r.record("runLanguages", value.runs.map { $0.languageIdentifier })
}
