// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_stacked_acute_macRoman(_ r: Recorder) {
    let data = "e\u{301}\u{301}x".data(using: .macOSRoman, allowLossyConversion: true)
    r.record("bytes", data.map { $0.map { Int($0) } })
}
