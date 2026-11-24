// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_signs(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("minus", f.number(from: "-5")?.doubleValue)
    r.record("plus", f.number(from: "+5")?.doubleValue)
    r.record("doubleMinus", f.number(from: "--5")?.doubleValue)
    r.record("trailingMinus", f.number(from: "5-")?.doubleValue)
    r.record("unicodeMinus", f.number(from: "\u{2212}5")?.doubleValue)
}
