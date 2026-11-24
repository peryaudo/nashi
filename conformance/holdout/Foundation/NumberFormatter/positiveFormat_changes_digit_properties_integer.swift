// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_changes_digit_properties_integer(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "00"
    r.record("minimumIntegerDigits", f.minimumIntegerDigits)
    r.record("minimumFractionDigits", f.minimumFractionDigits)
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
    r.record("string", f.string(from: 7.6))
}
