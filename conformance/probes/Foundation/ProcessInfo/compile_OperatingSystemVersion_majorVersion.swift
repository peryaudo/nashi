// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_majorVersion(_ r: Recorder) {
    let path: KeyPath<OperatingSystemVersion, Int> = \OperatingSystemVersion.majorVersion
    _ = path
    r.record("compiled", true)
}
