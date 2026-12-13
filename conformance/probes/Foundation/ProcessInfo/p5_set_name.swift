// SPDX-License-Identifier: Apache-2.0
// P5: after setting processName to a name, what it reads.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p5_set_name(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let old = p.processName
    p.processName = "probe.name"
    r.record("read", p.processName)
    r.record("arguments0_unchanged", p.arguments[0] == CommandLine.arguments[0])
    p.processName = old
}
