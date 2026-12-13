// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_Key_init_rawValue(_ r: Recorder) {
    let f0: (String) -> NSLocale.Key = NSLocale.Key.init(rawValue:); _ = f0
    r.record("compiled", true)
}
