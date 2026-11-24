// SPDX-License-Identifier: Apache-2.0
// 300 repeated bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_repeating_large(_ r: Recorder) {
    let d = Data(repeating: 0x5A, count: 300)
    r.record("count", d.count)
    r.record("allSame", d.allSatisfy { $0 == 0x5A })
}
