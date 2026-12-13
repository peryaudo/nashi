// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_positiveFormat_indian_grouping_pattern(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#,##,##0.00"
    r.record("sizes", [f.groupingSize, f.secondaryGroupingSize])
    r.record("string", f.string(from: 98765432.1))
}
