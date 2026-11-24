// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_single_byte_encodings(_ r: Recorder) {
    r.record("ascii", "abc".lengthOfBytes(using: .ascii))
    r.record("latin1", "\u{E9}\u{FF}".lengthOfBytes(using: .isoLatin1))
}
