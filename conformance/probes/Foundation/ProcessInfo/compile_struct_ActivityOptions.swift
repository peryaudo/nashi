// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_struct_ActivityOptions(_ r: Recorder) {
    let o: ProcessInfo.ActivityOptions = []
    let raw: UInt64 = o.rawValue
    _ = raw
    r.record("compiled", true)
}
