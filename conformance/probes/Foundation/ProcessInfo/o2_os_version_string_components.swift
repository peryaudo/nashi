// SPDX-License-Identifier: Apache-2.0
// O2: the version string holds the major.minor numbers of operatingSystemVersion and is the same on a second read.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o2_os_version_string_components(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let v = p.operatingSystemVersion
    let first = p.operatingSystemVersionString
    r.record("has_components", first.contains("\(v.majorVersion).\(v.minorVersion)"))
    r.record("same", first == p.operatingSystemVersionString)
}
