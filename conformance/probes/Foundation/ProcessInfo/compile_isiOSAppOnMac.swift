// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_isiOSAppOnMac(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, Bool> = \ProcessInfo.isiOSAppOnMac
    _ = path
    r.record("compiled", true)
}
