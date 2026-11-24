// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_updates_affixes(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeFormat = "<#,##0.###>"
    r.record("negativePrefix", f.negativePrefix)
    r.record("negativeSuffix", f.negativeSuffix)
}
