// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_cyrillic(_ r: Recorder) {
    r.record("value", "\u{414}\u{410}".caseInsensitiveCompare("\u{434}\u{430}").rawValue)
}
