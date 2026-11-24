// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_non_ascii(_ r: Recorder) {
    r.record("accent", "\u{C9}t\u{E9}".caseInsensitiveCompare("\u{E9}T\u{C9}").rawValue)
    r.record("greek", "\u{3A3}\u{3A9}".caseInsensitiveCompare("\u{3C3}\u{3C9}").rawValue)
}
