// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an ending option without a line length.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_line_ending_without_length(_ r: Recorder) {
    let d = Data((0..<60).map { UInt8($0) })
    let s = d.base64EncodedString(options: .endLineWithLineFeed)
    r.record("sameAsPlain", s == d.base64EncodedString())
    r.record("length", s.utf8.count)
}
