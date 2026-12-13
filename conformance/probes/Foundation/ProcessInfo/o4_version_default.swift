// SPDX-License-Identifier: Apache-2.0
// O4: OperatingSystemVersion() components.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o4_version_default(_ r: Recorder) {
    let v = OperatingSystemVersion()
    r.record("components", [v.majorVersion, v.minorVersion, v.patchVersion])
}
