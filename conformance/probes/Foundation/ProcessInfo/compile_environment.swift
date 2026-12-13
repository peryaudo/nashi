// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_environment(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, [String: String]> = \ProcessInfo.environment
    _ = path
    r.record("compiled", true)
}
