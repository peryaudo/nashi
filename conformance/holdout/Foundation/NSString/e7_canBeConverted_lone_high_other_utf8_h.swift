// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e7_canBeConverted_lone_high_other_utf8_h(_ r: Recorder) {
    let s = NSString(characters: [UInt16]([0x7A, 0xD800]), length: 2)
    let can = s.canBeConverted(to: NSUTF8StringEncoding)
    r.record("canBeConverted", can)
    r.record("equals_data_not_nil", can == (s.data(using: NSUTF8StringEncoding) != nil))
}
