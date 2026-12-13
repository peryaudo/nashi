// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_continent(_ r: Recorder) {
    let p0: KeyPath<Locale.Region, Locale.Region?> = \Locale.Region.continent; _ = p0
    r.record("compiled", true)
}
