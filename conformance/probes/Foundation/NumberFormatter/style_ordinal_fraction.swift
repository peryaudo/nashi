// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_ordinal_fraction(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .ordinal
    r.record("string", f.string(from: 2.5))
    r.record("negative", f.string(from: -3))
}
