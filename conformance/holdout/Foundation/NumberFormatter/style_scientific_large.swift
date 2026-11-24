// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_scientific_large(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    r.record("strings", [10.0, 123456789.0, 2.5e-3].map { f.string(from: NSNumber(value: $0)) })
}
