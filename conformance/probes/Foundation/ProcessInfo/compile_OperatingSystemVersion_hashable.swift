// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_hashable(_ r: Recorder) {
    let a = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    let b = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    let s: Set<[Int]> = [
        [a.majorVersion, a.minorVersion, a.patchVersion],
        [b.majorVersion, b.minorVersion, b.patchVersion],
    ]
    r.record("count", s.count)
}
