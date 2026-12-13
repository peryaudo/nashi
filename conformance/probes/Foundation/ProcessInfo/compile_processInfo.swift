// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_processInfo(_ r: Recorder) {
    let p: ProcessInfo = ProcessInfo.processInfo
    _ = p
    r.record("compiled", true)
}
