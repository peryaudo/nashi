// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_subcontinent(_ r: Recorder) {
    let p0: KeyPath<Locale.Region, Locale.Region?> = \Locale.Region.subcontinent; _ = p0
    r.record("compiled", true)
}
