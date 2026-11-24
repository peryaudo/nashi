// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positivePrefix_updates_positive_format(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positivePrefix = "<"
    f.positiveSuffix = ">"
    r.record("positiveFormat", f.positiveFormat)
}
