// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_prefix(_ r: Recorder) {
    r.record("shorterFirst", "abc".caseInsensitiveCompare("ABCD").rawValue)
    r.record("longerFirst", "ABCD".caseInsensitiveCompare("abc").rawValue)
}
