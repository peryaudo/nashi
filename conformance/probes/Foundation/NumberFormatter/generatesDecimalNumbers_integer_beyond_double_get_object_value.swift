// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_generatesDecimalNumbers_integer_beyond_double_get_object_value(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.generatesDecimalNumbers = true
    var obj: AnyObject?
    var ok = true
    do { try f.getObjectValue(&obj, for: "9007199254740993", range: nil) } catch { ok = false }
    r.record("ok", ok)
    r.record("text", (obj as? NSNumber)?.stringValue)
}
