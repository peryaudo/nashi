// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_locale_set_get_with_keywords(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "de_DE@calendar=gregorian;numbers=latn")
    r.record("identifier", f.locale?.identifier)
}
