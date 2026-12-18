// SPDX-License-Identifier: Apache-2.0
import Foundation
import Metal
import ProbeKit

func probe_Foundation_ProcessInfo_compile_hasPerformanceProfile(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let f: (ProcessInfo) -> (NSProcessPerformanceProfile) -> Bool = ProcessInfo.hasPerformanceProfile(_:)
        _ = f
        r.record("compiled", true)
    }
}
