// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_struct_OperatingSystemVersion(_ r: Recorder) {
    let v = OperatingSystemVersion()
    let m: OperatingSystemVersion = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    let p: (Int, Int, Int) = (v.majorVersion, m.minorVersion, m.patchVersion)
    _ = p
    r.record("compiled", true)
}
