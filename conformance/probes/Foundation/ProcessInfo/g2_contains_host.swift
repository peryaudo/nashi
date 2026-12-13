// SPDX-License-Identifier: Apache-2.0
// G2: whether the string holds the host name.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g2_contains_host(_ r: Recorder) {
    let s = ProcessInfo.processInfo.globallyUniqueString
    let h = ProcessInfo.processInfo.hostName
    r.record("contains_host", s.contains(h))
}
