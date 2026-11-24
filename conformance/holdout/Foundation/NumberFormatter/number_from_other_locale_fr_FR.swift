// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_other_locale_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    r.record("comma", f.number(from: "1234,5")?.doubleValue)
    r.record("asciiSpaceGroup", f.number(from: "1 234,5")?.doubleValue)
    r.record("point", f.number(from: "1234.5")?.doubleValue)
}
