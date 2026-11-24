// SPDX-License-Identifier: Apache-2.0
// Output shorter than one line, with a line length set.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_short_with_line_length(_ r: Recorder) {
    let s = Data("hello".utf8).base64EncodedString(options: .lineLength64Characters)
    r.record("string", s)
}
