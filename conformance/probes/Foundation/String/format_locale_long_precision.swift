// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_long_precision(_ r: Recorder) {
    let text = String(format: "%.800f", locale: Locale(identifier: "de_DE"), 1.5)
    r.record("count", text.utf16.count)
    r.record("text", text)
}
