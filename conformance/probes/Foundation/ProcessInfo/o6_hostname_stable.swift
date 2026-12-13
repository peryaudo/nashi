// SPDX-License-Identifier: Apache-2.0
// O6: hostName is non-empty, has no whitespace or newline and is the same on a second read.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o6_hostname_stable(_ r: Recorder) {
    let n = ProcessInfo.processInfo.hostName
    r.record("nonempty", !n.isEmpty)
    r.record("no_whitespace", n.rangeOfCharacter(from: .whitespacesAndNewlines) == nil)
    r.record("same_on_second_read", n == ProcessInfo.processInfo.hostName)
}
