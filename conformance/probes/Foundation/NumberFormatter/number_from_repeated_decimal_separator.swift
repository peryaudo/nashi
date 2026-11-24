// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_repeated_decimal_separator(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("two", f.number(from: "4.5.6")?.doubleValue)
    r.record("leadingTwo", f.number(from: "..5")?.doubleValue)
    r.record("leadingOne", f.number(from: ".5")?.doubleValue)
    r.record("trailingOne", f.number(from: "5.")?.doubleValue)
}
