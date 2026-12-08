// SPDX-License-Identifier: Apache-2.0
// Unspecified: a space after valid padding without .ignoreUnknownCharacters.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_padding_then_space(_ r: Recorder) {
    let d = Data(base64Encoded: "aGVsbG8= ")
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
