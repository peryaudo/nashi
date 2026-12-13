// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_isoRegions(_ r: Recorder) {
    let v0: [Locale.Region] = Locale.Region.isoRegions; _ = v0
    r.record("compiled", true)
}
