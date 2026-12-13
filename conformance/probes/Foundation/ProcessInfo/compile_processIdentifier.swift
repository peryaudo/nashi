// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_processIdentifier(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, Int32> = \ProcessInfo.processIdentifier
    _ = path
    r.record("compiled", true)
}
