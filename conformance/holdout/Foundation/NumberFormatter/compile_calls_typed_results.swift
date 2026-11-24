// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_calls_typed_results(_ r: Recorder) {
    let f = NumberFormatter()
    let text: String? = f.string(from: NSNumber(value: 1))
    let number: NSNumber? = f.number(from: "1")
    let localized: String = NumberFormatter.localizedString(from: NSNumber(value: 1), number: .none)
    let behavior: NumberFormatter.Behavior = NumberFormatter.defaultFormatterBehavior()
    _ = (text, number, localized, behavior)
    r.record("compiled", true)
}
