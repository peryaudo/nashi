// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: which length applies when both line lengths are set.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_both_line_lengths(_ r: Recorder) {
    let d = Data((0..<90).map { UInt8($0) })
    let s = d.base64EncodedString(options: [.lineLength64Characters, .lineLength76Characters, .endLineWithLineFeed])
    r.record("lineLengths", s.split(separator: "\n", omittingEmptySubsequences: false).map { $0.utf8.count })
}
