// SPDX-License-Identifier: Apache-2.0
// Boundary: with .ignoreUnknownCharacters, a string of nothing but unknown characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_ignore_unknown_only_garbage(_ r: Recorder) {
    let d = Data(base64Encoded: "*!*", options: .ignoreUnknownCharacters)
    r.record("isNil", d == nil)
    r.record("count", d?.count)
}
