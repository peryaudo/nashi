// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_containingRegion(_ r: Recorder) {
    let p0: KeyPath<Locale.Region, Locale.Region?> = \Locale.Region.containingRegion; _ = p0
    r.record("compiled", true)
}
