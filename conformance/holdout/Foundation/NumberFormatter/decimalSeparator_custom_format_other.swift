// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalSeparator_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.decimalSeparator = "::"
    r.record("readBack", f.decimalSeparator)
    r.record("string", f.string(from: 0.125))
}
