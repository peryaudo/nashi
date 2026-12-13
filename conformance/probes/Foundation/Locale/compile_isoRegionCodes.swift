// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_isoRegionCodes(_ r: Recorder) {
    let v0: [String] = Locale.isoRegionCodes; _ = v0
    r.record("compiled", true)
}
