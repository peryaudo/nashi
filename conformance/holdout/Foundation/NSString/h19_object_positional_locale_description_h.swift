// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class TwoDescriptions: NSObject {
    override var description: String { "bare" }
    @objc(descriptionWithLocale:) func localeDescription(_ locale: Any?) -> String {
        locale == nil ? "absent" : "present"
    }
}

func probe_Foundation_NSString_h19_object_positional_locale_description_h(_ r: Recorder) {
    r.record("value", NSString.localizedStringWithFormat("%2$@/%1$@", "z", TwoDescriptions()) as String)
}
