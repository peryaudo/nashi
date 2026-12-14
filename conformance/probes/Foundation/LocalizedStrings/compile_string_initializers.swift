// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_compile_string_initializers(_ r: Recorder) {
    let key: (String.LocalizationValue, String?, Bundle?, Locale, StaticString?) -> String =
        String.init(localized:table:bundle:locale:comment:)
    let defaultValue: (StaticString, String.LocalizationValue, String?, Bundle?, Locale, StaticString?) -> String =
        String.init(localized:defaultValue:table:bundle:locale:comment:)
    let resource: (LocalizedStringResource) -> String = String.init(localized:)
    _ = (key, defaultValue, resource)
    r.record("compiled", true)
}
