// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_unknown_identifier(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "xx_YY")
    f.numberStyle = .decimal
    r.record("identifier", f.locale.identifier)
    r.record("string", f.string(from: 1234.5))
}
