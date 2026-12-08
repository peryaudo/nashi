// SPDX-License-Identifier: Apache-2.0
// Unspecified: two NUL bytes inside Base-64 data under .ignoreUnknownCharacters.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_ignore_unknown_nul_pair(_ r: Recorder) {
    let d = Data(base64Encoded: Data([0x41, 0x51, 0x00, 0x00, 0x49, 0x3D]), options: .ignoreUnknownCharacters)
    r.record("bytes", d.map { Array($0) })
}
