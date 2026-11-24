// SPDX-License-Identifier: Apache-2.0
// A line length of 76 with a line feed, three lines.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_line_length_76_line_feed(_ r: Recorder) {
    let d = Data((0..<130).map { UInt8($0) })
    let s = d.base64EncodedString(options: [.lineLength76Characters, .endLineWithLineFeed])
    r.record("lineLengths", s.split(separator: "\n", omittingEmptySubsequences: false).map { $0.utf8.count })
    r.record("string", s)
}
