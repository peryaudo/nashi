// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_class_ProcessInfo(_ r: Recorder) {
    let t: ProcessInfo.Type = ProcessInfo.self
    _ = t
    r.record("compiled", true)
}
