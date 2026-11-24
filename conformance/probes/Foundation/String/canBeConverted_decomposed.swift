// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_decomposed(_ r: Recorder) {
    r.record("latin1", "e\u{301}".canBeConverted(to: .isoLatin1))
    r.record("ascii", "e\u{301}".canBeConverted(to: .ascii))
}
