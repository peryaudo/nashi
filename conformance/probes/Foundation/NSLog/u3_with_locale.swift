// SPDX-License-Identifier: Apache-2.0
// U3: which of description and description(withLocale:) an %@ argument is asked for.
import Foundation
import ProbeKit

private final class LocaleBox: NSObject {
    var plain = 0
    var localized = 0
    override var description: String {
        plain += 1
        return "plain"
    }
    #if canImport(ObjectiveC)
    @objc(descriptionWithLocale:)
    #endif
    func description(withLocale locale: Any?) -> String {
        localized += 1
        return "localized"
    }
}

func probe_Foundation_NSLog_u3_with_locale(_ r: Recorder) {
    let box = LocaleBox()
    NSLog("%@", box)
    r.record("description_calls", box.plain)
    r.record("locale_calls", box.localized)
}
