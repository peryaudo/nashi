// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_partial_grapheme_receiver(_ r: Recorder) {
    r.record("value", "e\u{301}".compare("e").rawValue)
    r.record("longer", "e".compare("e\u{301}").rawValue)
}
