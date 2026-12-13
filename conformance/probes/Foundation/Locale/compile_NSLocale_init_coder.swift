// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_init_coder(_ r: Recorder) {
    let f0: (NSCoder) -> NSLocale? = NSLocale.init(coder:); _ = f0
    r.record("compiled", true)
}
