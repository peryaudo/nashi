// SPDX-License-Identifier: Apache-2.0
// init?(base64Encoded:) with a valid string.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_basic(_ r: Recorder) {
    let d = Data(base64Encoded: "aGVsbG8=")
    r.record("bytes", d.map { Array($0) })
}
