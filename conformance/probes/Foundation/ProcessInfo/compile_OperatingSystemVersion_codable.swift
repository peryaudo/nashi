// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_codable(_ r: Recorder) {
    let a = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    let data = try? JSONEncoder().encode(a)
    r.record("encoded", data != nil)
}
