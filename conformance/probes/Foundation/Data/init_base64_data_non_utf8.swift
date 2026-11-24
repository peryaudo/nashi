// SPDX-License-Identifier: Apache-2.0
// Boundary: input bytes that are not UTF-8 text.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_non_utf8(_ r: Recorder) {
    let d = Data(base64Encoded: Data([0xFF, 0xFE, 0xFD, 0xFC]))
    r.record("isNil", d == nil)
}
