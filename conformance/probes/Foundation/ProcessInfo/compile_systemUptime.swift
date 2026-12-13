// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_systemUptime(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, TimeInterval> = \ProcessInfo.systemUptime
    _ = path
    r.record("compiled", true)
}
