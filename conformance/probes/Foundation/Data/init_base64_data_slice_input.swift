// SPDX-License-Identifier: Apache-2.0
// Interaction: a slice as Base-64 input.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_slice_input(_ r: Recorder) {
    let text = Data("xxaGk=".utf8)
    let d = Data(base64Encoded: text[2...])
    r.record("bytes", d.map { Array($0) })
}
