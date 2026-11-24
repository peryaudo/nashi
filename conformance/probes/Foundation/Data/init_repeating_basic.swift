// SPDX-License-Identifier: Apache-2.0
// init(repeating:count:) repeats one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_repeating_basic(_ r: Recorder) {
    let d = Data(repeating: 0xAB, count: 4)
    r.record("bytes", Array(d))
}
