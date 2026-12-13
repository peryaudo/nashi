// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NumberingSystem_availableNumberingSystems(_ r: Recorder) {
    let v0: [Locale.NumberingSystem] = Locale.NumberingSystem.availableNumberingSystems; _ = v0
    r.record("compiled", true)
}
