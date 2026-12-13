// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_systemLanguages(_ r: Recorder) {
    let v0: [Locale.Language] = Locale.Language.systemLanguages; _ = v0
    r.record("compiled", true)
}
