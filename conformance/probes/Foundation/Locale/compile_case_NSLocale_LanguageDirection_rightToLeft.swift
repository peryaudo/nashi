// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_case_NSLocale_LanguageDirection_rightToLeft(_ r: Recorder) {
    let c0: NSLocale.LanguageDirection = .rightToLeft; _ = c0
    r.record("compiled", true)
}
