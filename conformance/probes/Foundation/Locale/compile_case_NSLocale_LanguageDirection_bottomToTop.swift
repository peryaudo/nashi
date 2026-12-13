// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_case_NSLocale_LanguageDirection_bottomToTop(_ r: Recorder) {
    let c0: NSLocale.LanguageDirection = .bottomToTop; _ = c0
    r.record("compiled", true)
}
