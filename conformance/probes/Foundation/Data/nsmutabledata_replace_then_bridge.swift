// SPDX-License-Identifier: Apache-2.0
// Interaction: an NSMutableData changed by replaceBytes converts to Data with the new bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_replace_then_bridge(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3, 4] as [UInt8], length: 4)
    m.replaceBytes(in: NSRange(location: 1, length: 2), withBytes: [8, 9] as [UInt8])
    let d = m as Data
    r.record("data", Array(d))
}
