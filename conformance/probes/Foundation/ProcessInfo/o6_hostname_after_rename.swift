// SPDX-License-Identifier: Apache-2.0
// O6: the host name does not follow the process name.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o6_hostname_after_rename(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let original = p.processName
    let first = p.hostName
    p.processName = "nashi-host"
    let second = p.hostName
    p.processName = original
    r.record("same", first == second)
    r.record("is_new_name", second == "nashi-host")
}
