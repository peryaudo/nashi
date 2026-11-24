// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_fragment_set(_ r: Recorder) {
    r.record("value", "part two#a/b?c=[d]".addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed))
}
