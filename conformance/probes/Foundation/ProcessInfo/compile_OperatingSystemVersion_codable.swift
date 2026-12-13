// SPDX-License-Identifier: Apache-2.0
// Whether OperatingSystemVersion itself conforms to Encodable / Decodable (dynamic checks).
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_codable(_ r: Recorder) {
    let a = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    r.record("encodable", (a as Any) is any Encodable)
    r.record("decodable", (a as Any) is any Decodable)
}
