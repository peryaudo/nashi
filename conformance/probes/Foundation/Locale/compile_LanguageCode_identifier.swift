// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_LanguageCode_identifier(_ r: Recorder) {
    let p0: KeyPath<Locale.LanguageCode, String> = \Locale.LanguageCode.identifier; _ = p0
    r.record("compiled", true)
}
