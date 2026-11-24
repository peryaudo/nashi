// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a line ending follows output that is exactly one line long.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_exact_line(_ r: Recorder) {
    let d = Data((0..<48).map { UInt8($0) })
    let s = d.base64EncodedString(options: [.lineLength64Characters, .endLineWithLineFeed])
    r.record("length", s.utf8.count)
    r.record("string", s)
}
