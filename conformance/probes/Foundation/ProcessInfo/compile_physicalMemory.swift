// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_physicalMemory(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, UInt64> = \ProcessInfo.physicalMemory
    _ = path
    r.record("compiled", true)
}
