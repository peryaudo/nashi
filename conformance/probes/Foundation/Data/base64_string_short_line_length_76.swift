// SPDX-License-Identifier: Apache-2.0
// Output shorter than one line, with a line length of 76 set.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_short_line_length_76(_ r: Recorder) {
    let s = Data("hi".utf8).base64EncodedString(options: .lineLength76Characters)
    r.record("string", s)
}
