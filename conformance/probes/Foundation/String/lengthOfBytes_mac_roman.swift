// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_mac_roman(_ r: Recorder) {
    r.record("ascii", "abc".lengthOfBytes(using: .macOSRoman))
    r.record("accent", "caf\u{E9}".lengthOfBytes(using: .macOSRoman))
    r.record("combined", "e\u{301}".lengthOfBytes(using: .macOSRoman))
    r.record("unconvertible", "\u{3042}".lengthOfBytes(using: .macOSRoman))
    r.record("empty", "".lengthOfBytes(using: .macOSRoman))
}
