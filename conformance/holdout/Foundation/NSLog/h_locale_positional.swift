// SPDX-License-Identifier: Apache-2.0
// U8: the locale received for an object named by a positional specifier.
import Foundation
import ProbeKit

// Counts what description(withLocale:) receives: nil, a locale object, or something else.
private final class LocaleBox: NSObject {
    var plain = 0
    var calls = 0
    var nilLocales = 0
    var localeObjects = 0
    override var description: String {
        plain += 1
        return "plain"
    }
    #if canImport(ObjectiveC)
    @objc(descriptionWithLocale:)
    #endif
    func description(withLocale locale: Any?) -> String {
        calls += 1
        if let locale {
            if locale is NSLocale { localeObjects += 1 }
        } else {
            nilLocales += 1
        }
        return "localized"
    }
}

func probe_Foundation_NSLog_h_locale_positional(_ r: Recorder) {
    let box = LocaleBox()
    NSLog("%2$@ %1$@", "tail", box)
    r.record("locale_calls", box.calls)
    r.record("nil_locales", box.nilLocales)
    r.record("locale_objects", box.localeObjects)
}
