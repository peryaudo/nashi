// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_explicit_latin_narrow(_ r: Recorder) {
    for identifier in ["fr-CH", "fr-CH-u-nu-latn", "en-US-u-nu-latn"] {
        let locale = Locale(identifier: identifier)
        let unsigned = String(format: "%hu|%hhu|%hu|%hhu", locale: locale,
                              -1 as Int32, -1 as Int32, 70000 as Int32, 300 as Int32)
        let signed = String(format: "%hd|%hhd|%hd|%+hd", locale: locale,
                            40000 as Int32, 200 as Int32, -12345 as Int32, 12345 as Int32)
        r.record(identifier + " unsigned", unsigned)
        r.record(identifier + " signed", signed)
    }
}
