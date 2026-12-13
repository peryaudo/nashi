// SPDX-License-Identifier: Apache-2.0
// O2: the version string does not follow the process name.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o2_os_version_string_after_rename(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let original = p.processName
    let first = p.operatingSystemVersionString
    p.processName = "nashi-version"
    let second = p.operatingSystemVersionString
    p.processName = original
    r.record("same", first == second)
}
