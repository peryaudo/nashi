// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_superclass_NSObject(_ r: Recorder) {
    let o: NSObject = ProcessInfo.processInfo
    let s: NSObject.Type? = ProcessInfo.superclass()
    _ = o
    _ = s
    r.record("compiled", true)
}
