// SPDX-License-Identifier: Apache-2.0
// Interaction: append(contentsOf:) with a lazily mapped sequence.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_lazy_sequence(_ r: Recorder) {
    var d = Data()
    d.append(contentsOf: [1, 2, 3].lazy.map { UInt8($0 + 100) })
    r.record("bytes", Array(d))
}
