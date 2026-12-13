// SPDX-License-Identifier: Apache-2.0
// P4: processName equals the last path component of arguments[0].
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p4_name_vs_arguments0(_ r: Recorder) {
    let a0 = ProcessInfo.processInfo.arguments[0]
    let last = a0.split(separator: "/").last.map(String.init) ?? a0
    r.record("equal", ProcessInfo.processInfo.processName == last)
}
