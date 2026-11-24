// SPDX-License-Identifier: Apache-2.0
// Output that is exactly two lines of 64 characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_exact_two_lines(_ r: Recorder) {
    let d = Data((0..<96).map { UInt8($0) })
    let s = d.base64EncodedString(options: [.lineLength64Characters, .endLineWithLineFeed])
    r.record("length", s.utf8.count)
    r.record("lineLengths", s.split(separator: "\n", omittingEmptySubsequences: false).map { $0.utf8.count })
}
