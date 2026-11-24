// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_setDefaultFormatterBehavior_new_instance(_ r: Recorder) {
    let before = NumberFormatter.defaultFormatterBehavior()
    NumberFormatter.setDefaultFormatterBehavior(.behavior10_4)
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("instanceIs10_4", f.formatterBehavior == .behavior10_4)
    r.record("string", f.string(from: 1234.5))
    NumberFormatter.setDefaultFormatterBehavior(before)
}
