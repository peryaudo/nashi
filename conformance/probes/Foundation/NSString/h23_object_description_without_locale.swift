// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class TwoDescriptions: NSObject {
    override var description: String { "plain" }
    @objc(descriptionWithLocale:) func localeDescription(_ locale: Any?) -> String {
        locale == nil ? "nilLocale" : "withLocale"
    }
}

func probe_Foundation_NSString_h23_object_description_without_locale(_ r: Recorder) {
    r.record("format", String(format: "%@", TwoDescriptions()))
    r.record("nilLocale", String(format: "%@", locale: nil, TwoDescriptions()))
}
