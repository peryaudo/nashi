// SPDX-License-Identifier: Apache-2.0
// Interaction: writing to the value leaves the NSData as it was.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_mutation_leaves_reference(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    var d = Data(referencing: n)
    d[0] = 9
    d.append(Data([4]))
    r.record("data", Array(d))
    r.record("referenceLength", n.length)
    r.record("referenceFirstByte", n.bytes.load(as: UInt8.self))
}
