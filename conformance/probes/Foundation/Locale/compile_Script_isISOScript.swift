// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Script_isISOScript(_ r: Recorder) {
    let p0: KeyPath<Locale.Script, Bool> = \Locale.Script.isISOScript; _ = p0
    r.record("compiled", true)
}
