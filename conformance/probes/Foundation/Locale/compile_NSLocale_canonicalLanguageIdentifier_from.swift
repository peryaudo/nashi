// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_canonicalLanguageIdentifier_from(_ r: Recorder) {
    let f0: (String) -> String = NSLocale.canonicalLanguageIdentifier(from:); _ = f0
    r.record("compiled", true)
}
