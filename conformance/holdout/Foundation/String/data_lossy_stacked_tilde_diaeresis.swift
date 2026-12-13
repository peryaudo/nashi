// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_stacked_tilde_diaeresis(_ r: Recorder) {
    let data = "n\u{303}\u{308}z".data(using: .windowsCP1252, allowLossyConversion: true)
    r.record("bytes", data.map { $0.map { Int($0) } })
}
