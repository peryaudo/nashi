// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_isOperatingSystemAtLeast(_ r: Recorder) {
    let f: (ProcessInfo) -> (OperatingSystemVersion) -> Bool = ProcessInfo.isOperatingSystemAtLeast
    _ = f
    r.record("compiled", true)
}
