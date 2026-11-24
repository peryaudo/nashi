// SPDX-License-Identifier: Apache-2.0
// A line length with both ending options set.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_line_length_64_both_endings(_ r: Recorder) {
    let d = Data((0..<60).map { UInt8($0) })
    r.record("string", d.base64EncodedString(options: [.lineLength64Characters, .endLineWithCarriageReturn, .endLineWithLineFeed]))
}
