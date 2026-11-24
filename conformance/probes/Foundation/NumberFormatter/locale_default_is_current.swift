// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_default_is_current(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("sameIdentifier", f.locale.identifier == Locale.current.identifier)
    r.record("equal", f.locale == Locale.current)
}
