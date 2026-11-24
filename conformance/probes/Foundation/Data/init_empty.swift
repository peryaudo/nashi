// SPDX-License-Identifier: Apache-2.0
// init() gives a buffer without bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_empty(_ r: Recorder) {
    let d = Data()
    r.record("count", d.count)
    r.record("isEmpty", d.isEmpty)
    r.record("bytes", Array(d))
}
