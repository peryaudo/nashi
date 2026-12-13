// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_equatable(_ r: Recorder) {
    let a = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    let b = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    let c = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 4)
    func same(_ x: OperatingSystemVersion, _ y: OperatingSystemVersion) -> Bool {
        x.majorVersion == y.majorVersion && x.minorVersion == y.minorVersion && x.patchVersion == y.patchVersion
    }
    r.record("equal", same(a, b))
    r.record("different", same(a, c))
}
