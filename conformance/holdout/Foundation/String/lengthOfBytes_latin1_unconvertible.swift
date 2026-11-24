// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_latin1_unconvertible(_ r: Recorder) {
    r.record("value", "a\u{3042}".lengthOfBytes(using: .isoLatin1))
}
