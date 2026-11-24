// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a string without its padding is valid.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_missing_padding(_ r: Recorder) {
    let d = Data(base64Encoded: "aGVsbG8")
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
