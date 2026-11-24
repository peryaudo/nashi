// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_decomposed(_ r: Recorder) {
    r.record("utf8", "e\u{301}".lengthOfBytes(using: .utf8))
    r.record("utf16", "e\u{301}".lengthOfBytes(using: .utf16))
    r.record("latin1", "e\u{301}".lengthOfBytes(using: .isoLatin1))
}
