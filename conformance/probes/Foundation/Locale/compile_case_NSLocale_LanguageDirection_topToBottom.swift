// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_case_NSLocale_LanguageDirection_topToBottom(_ r: Recorder) {
    let c0: NSLocale.LanguageDirection = .topToBottom; _ = c0
    r.record("compiled", true)
}
