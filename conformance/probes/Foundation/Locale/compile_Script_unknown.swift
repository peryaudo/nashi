// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Script_unknown(_ r: Recorder) {
    let v0: Locale.Script = Locale.Script.unknown; _ = v0
    r.record("compiled", true)
}
