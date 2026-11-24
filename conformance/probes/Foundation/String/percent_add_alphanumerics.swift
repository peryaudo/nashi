// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_alphanumerics(_ r: Recorder) {
    r.record("value", "aZ0-_.~\u{E9}\u{3042}".addingPercentEncoding(withAllowedCharacters: .alphanumerics))
}
