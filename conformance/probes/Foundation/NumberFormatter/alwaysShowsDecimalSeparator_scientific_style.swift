// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_alwaysShowsDecimalSeparator_scientific_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    let plain = f.string(from: 200000)
    f.alwaysShowsDecimalSeparator = true
    let shown = f.string(from: 200000)
    r.record("strings", [plain, shown])
}
