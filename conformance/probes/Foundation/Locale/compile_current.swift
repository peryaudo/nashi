// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_current(_ r: Recorder) {
    let v0: Locale = Locale.current; _ = v0
    r.record("compiled", true)
}
