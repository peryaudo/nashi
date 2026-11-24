// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_locale_set_nil(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.locale = nil
    r.record("isNil", f.locale == nil)
    r.record("isJapanese", f.locale?.identifier == "ja_JP")
    r.record("identifierEqualsCurrent", f.locale?.identifier == Locale.current.identifier)
}
