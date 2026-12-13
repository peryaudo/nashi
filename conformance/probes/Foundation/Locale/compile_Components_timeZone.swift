// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_timeZone(_ r: Recorder) {
    let p0: KeyPath<Locale.Components, TimeZone?> = \Locale.Components.timeZone; _ = p0
    r.record("compiled", true)
}
