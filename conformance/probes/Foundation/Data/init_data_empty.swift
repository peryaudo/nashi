// SPDX-License-Identifier: Apache-2.0
// Boundary: init(_:) with an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_data_empty(_ r: Recorder) {
    let d = Data(Data())
    r.record("count", d.count)
}
