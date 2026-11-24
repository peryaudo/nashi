// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_user_set(_ r: Recorder) {
    r.record("value", "jo:hn@ex/a?b".addingPercentEncoding(withAllowedCharacters: .urlUserAllowed))
}
