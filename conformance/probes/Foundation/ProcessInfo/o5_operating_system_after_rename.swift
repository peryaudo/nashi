// SPDX-License-Identifier: Apache-2.0
// O5: whether renaming the process changes the deprecated operating system queries.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o5_operating_system_after_rename(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let system = p.operatingSystem()
    let systemName = p.operatingSystemName()
    let original = p.processName
    p.processName = "probe"
    r.record("system_same", p.operatingSystem() == system)
    r.record("name_same", p.operatingSystemName() == systemName)
    p.processName = original
}
