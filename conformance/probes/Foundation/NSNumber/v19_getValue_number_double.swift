// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v19_getValue_number_double(_ r: Recorder) {
    let n = NSNumber(value: Double(2.5))
    r.record("objCType", String(cString: n.objCType))
    var plain: Double = 0
    withUnsafeMutableBytes(of: &plain) { n.getValue($0.baseAddress!) }
    var sized: Double = 0
    withUnsafeMutableBytes(of: &sized) { n.getValue($0.baseAddress!, size: MemoryLayout<Double>.size) }
    r.record("value", String(plain))
    r.record("sameAsSized", plain.bitPattern == sized.bitPattern)
}
