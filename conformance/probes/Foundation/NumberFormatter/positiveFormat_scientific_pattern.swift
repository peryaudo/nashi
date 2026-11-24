// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_scientific_pattern(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.positiveFormat = "0.###E0"
    r.record("strings", [12345.0, 0.00012, 1.0].map { f.string(from: NSNumber(value: $0)) })
}
