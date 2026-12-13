// SPDX-License-Identifier: Apache-2.0
// O3: isOperatingSystemAtLeast with the running version.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o3_at_least_self(_ r: Recorder) {
    let v = ProcessInfo.processInfo.operatingSystemVersion
    r.record("self", ProcessInfo.processInfo.isOperatingSystemAtLeast(v))
    r.record("zero", ProcessInfo.processInfo.isOperatingSystemAtLeast(OperatingSystemVersion()))
}
