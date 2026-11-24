// SPDX-License-Identifier: Apache-2.0
// Boundary: append(contentsOf:) with an empty sequence.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_empty_sequence(_ r: Recorder) {
    var d = Data([1])
    d.append(contentsOf: AnySequence<UInt8>([]))
    r.record("bytes", Array(d))
}
