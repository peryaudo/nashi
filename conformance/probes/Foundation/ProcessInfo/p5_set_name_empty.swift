// SPDX-License-Identifier: Apache-2.0
// P5: after setting processName to the empty string, what it reads.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p5_set_name_empty(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let old = p.processName
    p.processName = ""
    r.record("read", p.processName)
    p.processName = old
}
