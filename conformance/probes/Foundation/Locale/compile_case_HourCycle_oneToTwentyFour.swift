// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_case_HourCycle_oneToTwentyFour(_ r: Recorder) {
    let c0: Locale.HourCycle = .oneToTwentyFour; _ = c0
    r.record("compiled", true)
}
