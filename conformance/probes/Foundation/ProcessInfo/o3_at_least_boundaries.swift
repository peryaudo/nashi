// SPDX-License-Identifier: Apache-2.0
// O3: isOperatingSystemAtLeast one step above the running version in each component.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o3_at_least_boundaries(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let v = p.operatingSystemVersion
    r.record("patch_plus_1", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: v.majorVersion, minorVersion: v.minorVersion, patchVersion: v.patchVersion + 1)))
    r.record("minor_plus_1", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: v.majorVersion, minorVersion: v.minorVersion + 1, patchVersion: 0)))
    r.record("major_plus_1", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: v.majorVersion + 1, minorVersion: 0, patchVersion: 0)))
    r.record("major_minus_1_minor_99", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: v.majorVersion - 1, minorVersion: 99, patchVersion: 99)))
}
