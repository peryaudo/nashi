// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e7_canBeConverted_chinese_latin1_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("\u{4E2D}")
    let can = s.canBeConverted(to: NSISOLatin1StringEncoding)
    r.record("canBeConverted", can)
    r.record("equals_data_not_nil", can == (s.data(using: NSISOLatin1StringEncoding) != nil))
}
