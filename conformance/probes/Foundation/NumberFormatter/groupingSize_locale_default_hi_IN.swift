// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSize_locale_default_hi_IN(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "hi_IN")
    f.numberStyle = .decimal
    r.record("groupingSize", f.groupingSize)
    r.record("secondaryGroupingSize", f.secondaryGroupingSize)
}
