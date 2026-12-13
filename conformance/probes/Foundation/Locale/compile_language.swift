// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_language(_ r: Recorder) {
    let p0: KeyPath<Locale, Locale.Language> = \Locale.language; _ = p0
    r.record("compiled", true)
}
