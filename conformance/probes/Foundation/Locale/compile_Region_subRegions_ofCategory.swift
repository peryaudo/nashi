// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_subRegions_ofCategory(_ r: Recorder) {
    let f0: (Locale.Region) -> (Locale.Region.Category) -> [Locale.Region] = Locale.Region.subRegions(ofCategory:); _ = f0
    r.record("compiled", true)
}
