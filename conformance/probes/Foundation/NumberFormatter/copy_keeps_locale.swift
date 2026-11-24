// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_copy_keeps_locale(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    let copy = f.copy() as? NumberFormatter
    r.record("identifier", copy?.locale.identifier)
    r.record("string", copy?.string(from: 1234.5))
}
