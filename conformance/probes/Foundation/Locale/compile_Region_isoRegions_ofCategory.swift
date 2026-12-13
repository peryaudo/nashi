// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_isoRegions_ofCategory(_ r: Recorder) {
    let f0: (Locale.Region.Category) -> [Locale.Region] = Locale.Region.isoRegions(ofCategory:); _ = f0
    r.record("compiled", true)
}
