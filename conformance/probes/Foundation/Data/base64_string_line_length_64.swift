// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the line ending inserted when only a line length is set.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_line_length_64(_ r: Recorder) {
    let d = Data((0..<60).map { UInt8($0) })
    r.record("string", d.base64EncodedString(options: .lineLength64Characters))
}
