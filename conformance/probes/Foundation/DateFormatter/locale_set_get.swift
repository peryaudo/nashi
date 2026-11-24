// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_locale_set_get(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "fr_CA")
    r.record("identifier", f.locale?.identifier)
}
