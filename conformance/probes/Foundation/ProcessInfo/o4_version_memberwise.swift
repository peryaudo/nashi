// SPDX-License-Identifier: Apache-2.0
// O4: the memberwise initializer keeps its three values.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o4_version_memberwise(_ r: Recorder) {
    let v = OperatingSystemVersion(majorVersion: 10, minorVersion: 9, patchVersion: 3)
    r.record("components", [v.majorVersion, v.minorVersion, v.patchVersion])
}
