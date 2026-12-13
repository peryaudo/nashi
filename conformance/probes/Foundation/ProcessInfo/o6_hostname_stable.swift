// SPDX-License-Identifier: Apache-2.0
// O6: hostName is non-empty, has no whitespace or newline and is the same on a second read.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o6_hostname_stable(_ r: Recorder) {
    let n = ProcessInfo.processInfo.hostName
    r.record("nonempty", !n.isEmpty)
    // Scalar by scalar with the standard library, so that only hostName is under test. U+200B is
    // added because it has no White_Space property and Foundation's whitespace set may hold it.
    r.record("no_whitespace", !n.unicodeScalars.contains { $0.properties.isWhitespace || $0 == "\u{200B}" })
    r.record("same_on_second_read", n == ProcessInfo.processInfo.hostName)
}
