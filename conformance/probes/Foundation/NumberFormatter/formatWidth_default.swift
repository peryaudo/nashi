// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatWidth_default(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("unconfigured", f.formatWidth)
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("decimal", f.formatWidth)
}
