// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_case_LanguageCode_IdentifierType_alpha2(_ r: Recorder) {
    let c0: Locale.LanguageCode.IdentifierType = .alpha2; _ = c0
    r.record("compiled", true)
}
