// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_usesMetricSystem(_ r: Recorder) {
    let p0: KeyPath<NSLocale, Bool> = \NSLocale.usesMetricSystem; _ = p0
    r.record("compiled", true)
}
