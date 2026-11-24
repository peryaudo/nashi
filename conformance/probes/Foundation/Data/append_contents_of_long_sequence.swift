// SPDX-License-Identifier: Apache-2.0
// append(contentsOf:) with a sequence of 300 bytes that does not tell its length.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_long_sequence(_ r: Recorder) {
    var d = Data([0xFF])
    d.append(contentsOf: AnySequence<UInt8>((0..<300).lazy.map { UInt8($0 % 256) }))
    r.record("count", d.count)
    r.record("at1", d[1])
    r.record("last", d[300])
}
