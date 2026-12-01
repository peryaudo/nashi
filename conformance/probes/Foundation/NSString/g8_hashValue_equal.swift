// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g8_hashValue_equal(_ r: Recorder) {
    let a = NSRange(location: 1, length: 2)
    let b = NSRange(location: 1, length: 2)
    r.record("equal", a.hashValue == b.hashValue)
}
