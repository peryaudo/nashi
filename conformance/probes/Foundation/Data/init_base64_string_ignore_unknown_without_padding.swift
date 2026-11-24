// SPDX-License-Identifier: Apache-2.0
// With .ignoreUnknownCharacters, a string that lacks two padding characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_ignore_unknown_without_padding(_ r: Recorder) {
    let d = Data(base64Encoded: "aA", options: .ignoreUnknownCharacters)
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
