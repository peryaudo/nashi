// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_lineLayoutDirection(_ r: Recorder) {
    let p0: KeyPath<Locale.Language, Locale.LanguageDirection> = \Locale.Language.lineLayoutDirection; _ = p0
    r.record("compiled", true)
}
