// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_system(_ r: Recorder) {
    let v0: Locale = NSLocale.system; _ = v0
    r.record("compiled", true)
}
