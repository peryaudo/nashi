// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_supportsSecureCoding(_ r: Recorder) {
    let _: Bool = NSLocale.supportsSecureCoding
    r.record("compiled", true)
}
