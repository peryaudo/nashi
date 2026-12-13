// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_current(_ r: Recorder) {
    let v0: Locale = NSLocale.current; _ = v0
    r.record("compiled", true)
}
