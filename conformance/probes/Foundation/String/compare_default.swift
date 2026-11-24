// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_default(_ r: Recorder) {
    r.record("ascending", "apple".compare("banana").rawValue)
    r.record("descending", "pear".compare("grape").rawValue)
    r.record("same", "plum".compare("plum").rawValue)
}
