// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_mutable(_ r: Recorder) {
    var v = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    v.majorVersion = 4
    v.minorVersion = 5
    v.patchVersion = 6
    r.record("components", [v.majorVersion, v.minorVersion, v.patchVersion])
}
