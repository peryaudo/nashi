// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_LanguageCode_identifier_arg(_ r: Recorder) {
    let f0: (Locale.LanguageCode) -> (Locale.LanguageCode.IdentifierType) -> String? = Locale.LanguageCode.identifier(_:); _ = f0
    r.record("compiled", true)
}
