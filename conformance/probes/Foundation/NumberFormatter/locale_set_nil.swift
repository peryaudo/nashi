// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.locale = nil
    r.record("isNil", f.locale == nil)
    r.record("sameAsCurrent", f.locale?.identifier == Locale.current.identifier)
}
