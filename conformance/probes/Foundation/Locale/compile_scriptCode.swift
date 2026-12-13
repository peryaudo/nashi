// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_scriptCode(_ r: Recorder) {
    let p0: KeyPath<Locale, String?> = \Locale.scriptCode; _ = p0
    r.record("compiled", true)
}
