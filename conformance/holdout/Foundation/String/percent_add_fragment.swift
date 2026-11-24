// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_fragment(_ r: Recorder) {
    r.record("value", "sec tion#1?x[y]".addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed))
}
