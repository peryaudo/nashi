// SPDX-License-Identifier: Apache-2.0
// T5: description(withLocale:) with a member that answers description(withLocale:): which text appears.
import Foundation
import ProbeKit

/// A member that answers description(withLocale:) with one text and description with another.
private final class LocaleDescribed: NSObject {
    override var description: String { "PLAIN" }
    @objc func description(withLocale locale: Any?) -> String { "LOCALE" }
}

func probe_Foundation_NSSet_t5_locale_member_answers(_ r: Recorder) {
    let s = NSSet(array: [LocaleDescribed()])
    let d = s.description(withLocale: Locale(identifier: "en_US_POSIX"))
    r.record("shows_locale_text", d.contains("LOCALE"))
    r.record("shows_plain_text", d.contains("PLAIN"))
}
