// SPDX-License-Identifier: Apache-2.0
// init(_:) with a Data gives an equal value.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_data_copy(_ r: Recorder) {
    let source = Data([1, 2, 3])
    let d = Data(source)
    r.record("equal", d == source)
    r.record("bytes", Array(d))
}
