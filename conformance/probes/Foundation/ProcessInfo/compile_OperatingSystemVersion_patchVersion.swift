// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_OperatingSystemVersion_patchVersion(_ r: Recorder) {
    let path: KeyPath<OperatingSystemVersion, Int> = \OperatingSystemVersion.patchVersion
    _ = path
    r.record("compiled", true)
}
