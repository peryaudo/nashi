// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_format_literal_plural_marker(_ r: Recorder) {
    let locale = Locale(identifier: "en")
    r.record("formatted", String(format: "%#@v@", locale: locale, Int32(2)))
}
