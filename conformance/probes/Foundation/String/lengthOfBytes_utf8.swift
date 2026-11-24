// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_utf8(_ r: Recorder) {
    r.record("ascii", "abc".lengthOfBytes(using: .utf8))
    r.record("accent", "\u{E9}".lengthOfBytes(using: .utf8))
    r.record("nonBMP", "\u{1F600}".lengthOfBytes(using: .utf8))
}
