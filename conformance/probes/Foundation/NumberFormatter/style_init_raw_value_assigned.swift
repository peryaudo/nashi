// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_init_raw_value_assigned(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    if let style = NumberFormatter.Style(rawValue: NumberFormatter.Style.percent.rawValue) {
        f.numberStyle = style
    }
    r.record("string", f.string(from: 0.5))
}
