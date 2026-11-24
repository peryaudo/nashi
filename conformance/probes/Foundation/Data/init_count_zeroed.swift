// SPDX-License-Identifier: Apache-2.0
// init(count:) gives that many zero bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_count_zeroed(_ r: Recorder) {
    let d = Data(count: 5)
    r.record("bytes", Array(d))
}
