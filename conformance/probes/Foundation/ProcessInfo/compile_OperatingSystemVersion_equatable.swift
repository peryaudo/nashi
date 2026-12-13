// SPDX-License-Identifier: Apache-2.0
// Whether OperatingSystemVersion itself conforms to Equatable (dynamic check, compiles either way).
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_equatable(_ r: Recorder) {
    let a = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    r.record("conforms", (a as Any) is any Equatable)
}
