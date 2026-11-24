// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_unconvertible(_ r: Recorder) {
    r.record("ascii", "caf\u{E9}".lengthOfBytes(using: .ascii))
    r.record("latin1", "\u{20AC}".lengthOfBytes(using: .isoLatin1))
}
