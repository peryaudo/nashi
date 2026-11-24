// SPDX-License-Identifier: Apache-2.0
// With .ignoreUnknownCharacters line endings are skipped.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_ignore_unknown_newline(_ r: Recorder) {
    let d = Data(base64Encoded: "aGVs\r\nbG8=", options: .ignoreUnknownCharacters)
    r.record("bytes", d.map { Array($0) })
}
