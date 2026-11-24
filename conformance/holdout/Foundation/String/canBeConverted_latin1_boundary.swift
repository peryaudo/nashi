// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_latin1_boundary(_ r: Recorder) {
    r.record("last", "\u{FF}".canBeConverted(to: .isoLatin1))
    r.record("firstBeyond", "\u{100}".canBeConverted(to: .isoLatin1))
}
