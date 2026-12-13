// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class TwoDescriptions: NSObject {
    override var description: String { "bare" }
    @objc(descriptionWithLocale:) func localeDescription(_ locale: Any?) -> String {
        locale == nil ? "absent" : "present"
    }
}

func probe_Foundation_NSString_h23_object_arguments_without_locale_h(_ r: Recorder) {
    r.record("format", String(format: "%2$@/%1$@", arguments: ["z", TwoDescriptions()]))
    r.record("nilLocale", String(format: "%2$@/%1$@", locale: nil, arguments: ["z", TwoDescriptions()]))
}
