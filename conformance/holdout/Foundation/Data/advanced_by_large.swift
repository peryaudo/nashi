// SPDX-License-Identifier: Apache-2.0
// Advancing a 300-byte buffer by 290.
import Foundation
import ProbeKit

func probe_Foundation_Data_advanced_by_large(_ r: Recorder) {
    let d = Data((0..<300).map { UInt8($0 % 256) })
    let a = d.advanced(by: 290)
    r.record("bytes", Array(a))
    r.record("startIndex", a.startIndex)
}
