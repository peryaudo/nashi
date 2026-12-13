// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSize_locale_default_en_IN_lakh(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_IN")
    f.numberStyle = .decimal
    r.record("size", f.groupingSize)
    r.record("secondary", f.secondaryGroupingSize)
    r.record("text", f.string(from: NSNumber(value: 98765432.5)))
}
