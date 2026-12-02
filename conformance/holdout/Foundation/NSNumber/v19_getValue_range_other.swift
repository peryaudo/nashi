// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v19_getValue_range_other(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 7, length: 3))
    var plain = NSRange(location: 0, length: 0)
    withUnsafeMutableBytes(of: &plain) { v.getValue($0.baseAddress!) }
    var sized = NSRange(location: 0, length: 0)
    withUnsafeMutableBytes(of: &sized) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("location", plain.location)
    r.record("length", plain.length)
    r.record("sameAsSized", plain.location == sized.location && plain.length == sized.length)
}
