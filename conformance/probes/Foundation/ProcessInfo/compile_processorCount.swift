// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_processorCount(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, Int> = \ProcessInfo.processorCount
    _ = path
    r.record("compiled", true)
}
