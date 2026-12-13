// SPDX-License-Identifier: Apache-2.0
// O2: operatingSystemVersionString as a whole, and its prefix.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o2_os_version_string(_ r: Recorder) {
    let s = ProcessInfo.processInfo.operatingSystemVersionString
    r.record("string", s)
    r.record("prefix_version", s.hasPrefix("Version "))
}
