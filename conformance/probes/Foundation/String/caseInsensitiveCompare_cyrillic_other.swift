// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_cyrillic_other(_ r: Recorder) {
    r.record("equal", "\u{41F}\u{420}\u{418}".caseInsensitiveCompare("\u{43F}\u{440}\u{438}").rawValue)
    r.record("less", "\u{410}".caseInsensitiveCompare("\u{431}").rawValue)
    r.record("greek", "\u{3A3}".caseInsensitiveCompare("\u{3C3}").rawValue)
    r.record("longer", "\u{414}".caseInsensitiveCompare("\u{434}\u{430}").rawValue)
}
