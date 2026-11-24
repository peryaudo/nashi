// SPDX-License-Identifier: Apache-2.0
// A valid string that ends in two padding characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_two_padding(_ r: Recorder) {
    let d = Data(base64Encoded: "aA==")
    r.record("bytes", d.map { Array($0) })
}
