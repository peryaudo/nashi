// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_latin1(_ r: Recorder) {
    r.record("accent", "\u{E9}".canBeConverted(to: .isoLatin1))
    r.record("euro", "\u{20AC}".canBeConverted(to: .isoLatin1))
}
