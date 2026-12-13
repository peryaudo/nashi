// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_operatingSystemVersionString(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, String> = \ProcessInfo.operatingSystemVersionString
    _ = path
    r.record("compiled", true)
}
