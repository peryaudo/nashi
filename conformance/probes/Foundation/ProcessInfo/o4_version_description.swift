// SPDX-License-Identifier: Apache-2.0
// O4: String(describing:) of an OperatingSystemVersion.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o4_version_description(_ r: Recorder) {
    let v = OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)
    r.record("text", String(describing: v))
}
