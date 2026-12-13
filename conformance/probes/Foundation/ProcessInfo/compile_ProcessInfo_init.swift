// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_ProcessInfo_init(_ r: Recorder) {
    let p = ProcessInfo()
    r.record("compiled", true)
    r.record("isShared", p === ProcessInfo.processInfo)
}
