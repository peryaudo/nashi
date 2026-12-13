// SPDX-License-Identifier: Apache-2.0
// O5: operatingSystem() has the type () -> Int.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_operatingSystem(_ r: Recorder) {
    let f: (ProcessInfo) -> () -> Int = ProcessInfo.operatingSystem
    _ = f
    r.record("compiled", true)
}
