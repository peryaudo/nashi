// SPDX-License-Identifier: Apache-2.0
// O1: the three components of operatingSystemVersion.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o1_os_version(_ r: Recorder) {
    let v = ProcessInfo.processInfo.operatingSystemVersion
    r.record("components", [v.majorVersion, v.minorVersion, v.patchVersion])
}
