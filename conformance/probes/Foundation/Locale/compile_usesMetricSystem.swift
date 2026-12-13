// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_usesMetricSystem(_ r: Recorder) {
    let p0: KeyPath<Locale, Bool> = \Locale.usesMetricSystem; _ = p0
    r.record("compiled", true)
}
