// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_unconfigured_half(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("strings", [0.5, 1.5, 2.5, 1e6].map { f.string(from: NSNumber(value: $0)) })
}
