// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e7_canBeConverted_lone_surrogate_latin1(_ r: Recorder) {
    let s = NSString(characters: [UInt16]([0x61, 0xD83D]), length: 2)
    let can = s.canBeConverted(to: NSISOLatin1StringEncoding)
    r.record("canBeConverted", can)
    r.record("equals_data_not_nil", can == (s.data(using: NSISOLatin1StringEncoding) != nil))
}
