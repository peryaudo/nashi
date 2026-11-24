// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#,##0.00 'units'"
    f.positiveFormat = nil
    r.record("readBack", f.positiveFormat)
    r.record("string", f.string(from: 1234.5))
}
