// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_changes_digit_properties(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "0000.00#"
    r.record("minimumIntegerDigits", f.minimumIntegerDigits)
    r.record("minimumFractionDigits", f.minimumFractionDigits)
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
}
