// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_operatingSystemVersion(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, OperatingSystemVersion> = \ProcessInfo.operatingSystemVersion
    _ = path
    r.record("compiled", true)
}
