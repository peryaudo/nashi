// SPDX-License-Identifier: Apache-2.0
// With .ignoreUnknownCharacters unknown bytes are skipped.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_data_ignore_unknown(_ r: Recorder) {
    let d = Data(base64Encoded: Data("aGVs\nbG8=".utf8), options: .ignoreUnknownCharacters)
    r.record("bytes", d.map { Array($0) })
}
