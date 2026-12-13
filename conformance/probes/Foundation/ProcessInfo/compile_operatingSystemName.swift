// SPDX-License-Identifier: Apache-2.0
// O5: operatingSystemName() has the type () -> String.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_operatingSystemName(_ r: Recorder) {
    let f: (ProcessInfo) -> () -> String = ProcessInfo.operatingSystemName
    _ = f
    r.record("compiled", true)
}
