// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_umlaut_before_z(_ r: Recorder) {
    r.record("value", "\u{E4}".caseInsensitiveCompare("z").rawValue)
    r.record("reversed", "z".caseInsensitiveCompare("\u{E4}").rawValue)
}
