// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_init(_ r: Recorder) {
    let a = OperatingSystemVersion()
    let b = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    _ = a
    _ = b
    r.record("compiled", true)
}
