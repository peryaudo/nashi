// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_arguments_matches_variadic(_ r: Recorder) {
    let german = Locale(identifier: "de_DE")
    let viaArray = String(format: "%.2f|%d", locale: german, arguments: [0.5, 12])
    let viaVariadic = String(format: "%.2f|%d", locale: german, 0.5, 12)
    r.record("viaArray", viaArray)
    r.record("same", viaArray == viaVariadic)
}
