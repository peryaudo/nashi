// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_countryCode(_ r: Recorder) {
    let p0: KeyPath<NSLocale, String?> = \NSLocale.countryCode; _ = p0
    r.record("compiled", true)
}
