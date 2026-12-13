// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_NSLocale_Key(_ r: Recorder) {
    let t0: NSLocale.Key.Type = NSLocale.Key.self; _ = t0
    r.record("compiled", true)
}
