// SPDX-License-Identifier: Apache-2.0
// Holdout: the version string names the major version.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_version_string_parts(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    r.record("has_major", p.operatingSystemVersionString.contains(String(p.operatingSystemVersion.majorVersion)))
}
