// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_grouping_pattern(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.positiveFormat = "#,##,##0.0"
    r.record("groupingSize", f.groupingSize)
    r.record("secondaryGroupingSize", f.secondaryGroupingSize)
    r.record("string", f.string(from: 123456789.25))
}
