// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_isiOSAppOnVision(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, Bool> = \ProcessInfo.isiOSAppOnVision
    _ = path
    r.record("compiled", true)
}
