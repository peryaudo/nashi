// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class TwoDescriptions: NSObject {
    override var description: String { "plain" }
    @objc(descriptionWithLocale:) func localeDescription(_ locale: Any?) -> String {
        locale == nil ? "nilLocale" : "withLocale"
    }
}

func probe_Foundation_NSString_h21_array_element_locale_description(_ r: Recorder) {
    let array = NSArray(object: TwoDescriptions())
    r.record("value", NSString.localizedStringWithFormat("%@", array) as String)
}
