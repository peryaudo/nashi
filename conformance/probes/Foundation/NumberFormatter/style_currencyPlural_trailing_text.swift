// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_currencyPlural_trailing_text(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyPlural
    for id in ["de_DE", "fr_FR", "pl_PL"] {
        f.locale = Locale(identifier: id)
        guard let text = f.string(from: 12.5) else { r.record("\(id)_nil", true); continue }
        r.record("\(id)_string", text)
        r.record("\(id)_plain", f.number(from: text)?.doubleValue)
        r.record("\(id)_trailing", f.number(from: text + "!")?.doubleValue)
        var object: AnyObject?
        var range = NSRange(location: 0, length: (text + "!").utf16.count)
        var outcome = "returned"
        do { try f.getObjectValue(&object, for: text + "!", range: &range) } catch { outcome = "threw" }
        r.record("\(id)_outcome", outcome)
        r.record("\(id)_object", (object as? NSNumber)?.doubleValue)
        r.record("\(id)_range", [range.location, range.length])
    }
}
