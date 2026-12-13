// SPDX-License-Identifier: Apache-2.0
// Holdout: boundaries of isOperatingSystemAtLeast with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_at_least_edges(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let v = p.operatingSystemVersion
    r.record("patch_minus_1", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: v.majorVersion, minorVersion: v.minorVersion, patchVersion: v.patchVersion - 1)))
    r.record("minor_plus_1_patch_max", p.isOperatingSystemAtLeast(OperatingSystemVersion(majorVersion: v.majorVersion, minorVersion: v.minorVersion + 1, patchVersion: Int.max)))
}
