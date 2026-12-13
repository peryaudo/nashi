// SPDX-License-Identifier: Apache-2.0
// Holdout: memberwise initializer with other values.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_version_memberwise(_ r: Recorder) {
    let v = OperatingSystemVersion(majorVersion: 26, minorVersion: 0, patchVersion: 1)
    r.record("components", [v.majorVersion, v.minorVersion, v.patchVersion])
}
