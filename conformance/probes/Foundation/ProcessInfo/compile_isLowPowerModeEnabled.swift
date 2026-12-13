// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_isLowPowerModeEnabled(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, Bool> = \ProcessInfo.isLowPowerModeEnabled
    _ = path
    r.record("compiled", true)
}
