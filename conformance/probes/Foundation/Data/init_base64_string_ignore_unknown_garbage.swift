// SPDX-License-Identifier: Apache-2.0
// With .ignoreUnknownCharacters other characters outside the alphabet are skipped too.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_ignore_unknown_garbage(_ r: Recorder) {
    let d = Data(base64Encoded: "a*G V!s\tbG8=", options: .ignoreUnknownCharacters)
    r.record("bytes", d.map { Array($0) })
}
