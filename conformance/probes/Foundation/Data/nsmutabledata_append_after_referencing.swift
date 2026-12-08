// SPDX-License-Identifier: Apache-2.0
// Interaction: a Data made by init(referencing:) does not see a later append to the reference.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_append_after_referencing(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let d = Data(referencing: m)
    m.append([4] as [UInt8], length: 1)
    r.record("data", Array(d))
    r.record("referenceLength", m.length)
}
