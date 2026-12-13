// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_availableNumberingSystems(_ r: Recorder) {
    let p0: KeyPath<Locale, [Locale.NumberingSystem]> = \Locale.availableNumberingSystems; _ = p0
    r.record("compiled", true)
}
