// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_codable(_ r: Recorder) {
    let a = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    let dict = ["major": a.majorVersion, "minor": a.minorVersion, "patch": a.patchVersion]
    let data = try? JSONEncoder().encode(dict)
    let back = data.flatMap { try? JSONDecoder().decode([String: Int].self, from: $0) }
    r.record("roundTrip", back == dict)
}
