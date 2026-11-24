// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSize_default(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    var sizes = [f.groupingSize]
    for style in [NumberFormatter.Style.decimal, .currency, .percent, .scientific] {
        f.numberStyle = style
        sizes.append(f.groupingSize)
    }
    r.record("sizes", sizes)
}
