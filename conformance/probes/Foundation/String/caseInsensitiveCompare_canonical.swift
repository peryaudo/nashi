// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_canonical(_ r: Recorder) {
    r.record("value", "\u{E9}".caseInsensitiveCompare("E\u{301}").rawValue)
}
