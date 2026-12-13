// SPDX-License-Identifier: Apache-2.0
// O3: isOperatingSystemAtLeast with negative and Int.max components.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o3_at_least_extreme(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    r.record("negative", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: -1, minorVersion: -1, patchVersion: -1)))
    r.record("int_max", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: Int.max, minorVersion: Int.max, patchVersion: Int.max)))
    r.record("minor_negative_major_current", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: p.operatingSystemVersion.majorVersion, minorVersion: -5, patchVersion: 0)))
}
