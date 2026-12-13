// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_timeZone(_ r: Recorder) {
    let p0: KeyPath<Locale, TimeZone?> = \Locale.timeZone; _ = p0
    r.record("compiled", true)
}
