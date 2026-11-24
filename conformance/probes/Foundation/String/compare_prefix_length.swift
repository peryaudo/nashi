// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_prefix_length(_ r: Recorder) {
    r.record("longerFirst", "abc".compare("ab").rawValue)
    r.record("shorterFirst", "ab".compare("abc").rawValue)
}
