// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_canonicalLocaleIdentifier_from(_ r: Recorder) {
    let f0: (String) -> String = NSLocale.canonicalLocaleIdentifier(from:); _ = f0
    r.record("compiled", true)
}
