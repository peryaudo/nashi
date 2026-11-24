// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_cjk(_ r: Recorder) {
    r.record("value", "\u{65E5}\u{672C}".addingPercentEncoding(withAllowedCharacters: .urlHostAllowed))
}
