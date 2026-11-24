// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_unicode_encodings(_ r: Recorder) {
    let text = "a\u{E9}\u{3042}\u{1F600}"
    r.record("utf8", text.canBeConverted(to: .utf8))
    r.record("utf16", text.canBeConverted(to: .utf16))
    r.record("utf32", text.canBeConverted(to: .utf32))
}
