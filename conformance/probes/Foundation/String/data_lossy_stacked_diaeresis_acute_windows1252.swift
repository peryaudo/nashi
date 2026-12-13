// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_stacked_diaeresis_acute_windows1252(_ r: Recorder) {
    let data = "a\u{308}\u{301}x".data(using: .windowsCP1252, allowLossyConversion: true)
    r.record("bytes", data.map { $0.map { Int($0) } })
}
