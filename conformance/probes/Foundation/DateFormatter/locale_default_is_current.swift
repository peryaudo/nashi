// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_locale_default_is_current(_ r: Recorder) {
    let f = DateFormatter()
    r.record("isNil", f.locale == nil)
    r.record("identifierEqualsCurrent", f.locale?.identifier == Locale.current.identifier)
}
