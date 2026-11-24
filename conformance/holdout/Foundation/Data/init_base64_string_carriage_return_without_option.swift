// SPDX-License-Identifier: Apache-2.0
// A carriage return and line feed without the ignore option.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_carriage_return_without_option(_ r: Recorder) {
    let d = Data(base64Encoded: "aGk=\r\n")
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
