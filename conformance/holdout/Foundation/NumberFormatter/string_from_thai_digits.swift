// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_thai_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "th_TH@numbers=thai")
    f.numberStyle = .decimal
    r.record("string", f.string(from: 2468.25))
}
