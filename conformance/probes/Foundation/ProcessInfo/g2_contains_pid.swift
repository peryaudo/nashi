// SPDX-License-Identifier: Apache-2.0
// G2: whether the string holds the process identifier in decimal or hexadecimal.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g2_contains_pid(_ r: Recorder) {
    let s = ProcessInfo.processInfo.globallyUniqueString
    let pid = ProcessInfo.processInfo.processIdentifier
    r.record("decimal", s.contains(String(pid)))
    r.record("hex", s.uppercased().contains(String(pid, radix: 16, uppercase: true)))
}
