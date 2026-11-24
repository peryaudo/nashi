// SPDX-License-Identifier: Apache-2.0
// With .ignoreUnknownCharacters, zero bytes between the characters.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_ignore_unknown_nul(_ r: Recorder) {
    let d = Data(base64Encoded: Data([0x61, 0x00, 0x47, 0x6B, 0x00, 0x3D]), options: .ignoreUnknownCharacters)
    r.record("bytes", d.map { Array($0) })
}
