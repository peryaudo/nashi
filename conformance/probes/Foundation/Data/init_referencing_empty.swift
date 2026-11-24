// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty NSData.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_empty(_ r: Recorder) {
    let d = Data(referencing: NSData())
    r.record("count", d.count)
}
