// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_umlaut_no_locale(_ r: Recorder) {
    r.record("value", "\u{E4}".compare("z").rawValue)
    r.record("reversed", "z".compare("\u{E4}").rawValue)
}
