// SPDX-License-Identifier: Apache-2.0
// init(referencing:) gives the bytes of the NSData.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_referencing_basic(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let d = Data(referencing: n)
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
