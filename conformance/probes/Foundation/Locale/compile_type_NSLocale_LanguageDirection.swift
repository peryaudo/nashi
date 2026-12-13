// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_NSLocale_LanguageDirection(_ r: Recorder) {
    let t0: NSLocale.LanguageDirection.Type = NSLocale.LanguageDirection.self; _ = t0
    r.record("compiled", true)
}
