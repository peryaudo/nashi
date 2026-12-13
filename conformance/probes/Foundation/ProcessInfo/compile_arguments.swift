// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_arguments(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, [String]> = \ProcessInfo.arguments
    _ = path
    r.record("compiled", true)
}
