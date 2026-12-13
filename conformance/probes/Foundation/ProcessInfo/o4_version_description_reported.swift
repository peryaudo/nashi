// SPDX-License-Identifier: Apache-2.0
// O4: String(describing:) of the version the running system reports.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o4_version_description_reported(_ r: Recorder) {
    r.record("text", String(describing: ProcessInfo.processInfo.operatingSystemVersion))
}
