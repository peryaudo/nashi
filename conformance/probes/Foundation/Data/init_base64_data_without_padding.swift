// SPDX-License-Identifier: Apache-2.0
// A Data that lacks two padding bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_without_padding(_ r: Recorder) {
    let d = Data(base64Encoded: Data("aA".utf8))
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
