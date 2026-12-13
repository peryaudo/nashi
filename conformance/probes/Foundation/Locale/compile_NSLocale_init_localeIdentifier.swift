// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_init_localeIdentifier(_ r: Recorder) {
    let f0: (String) -> NSLocale = NSLocale.init(localeIdentifier:); _ = f0
    r.record("compiled", true)
}
