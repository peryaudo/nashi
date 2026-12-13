// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Region_world(_ r: Recorder) {
    let v0: Locale.Region = Locale.Region.world; _ = v0
    r.record("compiled", true)
}
