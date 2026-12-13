// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_strict_stacked_acute_windows1252(_ r: Recorder) {
    let data = "e\u{301}\u{301}x".data(using: .windowsCP1252, allowLossyConversion: false)
    r.record("bytes", data.map { $0.map { Int($0) } })
}
