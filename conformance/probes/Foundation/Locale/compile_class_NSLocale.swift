// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_class_NSLocale(_ r: Recorder) {
    let t0: NSLocale.Type = NSLocale.self; _ = t0
    let p0: NSObject.Type = NSLocale.self; _ = p0
    let m0: (String) -> NSLocale = NSLocale.init(localeIdentifier:); _ = m0
    r.record("compiled", true)
}
