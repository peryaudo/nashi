// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_hourCycle(_ r: Recorder) {
    let p0: KeyPath<Locale.Components, Locale.HourCycle?> = \Locale.Components.hourCycle; _ = p0
    r.record("compiled", true)
}
