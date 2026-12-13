// SPDX-License-Identifier: Apache-2.0
// Holdout: deprecated operating system queries under another process name.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_deprecated_os_queries(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let original = p.processName
    let before = [String(p.operatingSystem()), p.operatingSystemName()]
    p.processName = ""
    let after = [String(p.operatingSystem()), p.operatingSystemName()]
    p.processName = original
    r.record("before", before)
    r.record("same", before == after)
}
