// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a line feed is accepted without the ignore option.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_newline_without_option(_ r: Recorder) {
    let d = Data(base64Encoded: "aGVs\nbG8=")
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
