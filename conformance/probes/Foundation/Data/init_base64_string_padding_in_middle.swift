// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: padding followed by more characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_padding_in_middle(_ r: Recorder) {
    let d = Data(base64Encoded: "aGk=aGk=")
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
