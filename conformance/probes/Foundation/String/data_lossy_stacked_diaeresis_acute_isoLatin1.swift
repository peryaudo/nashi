// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_stacked_diaeresis_acute_isoLatin1(_ r: Recorder) {
    let data = "a\u{308}\u{301}x".data(using: .isoLatin1, allowLossyConversion: true)
    r.record("bytes", data.map { $0.map { Int($0) } })
}
