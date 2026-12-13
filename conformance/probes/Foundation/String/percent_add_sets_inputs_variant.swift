// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_sets_inputs_variant(_ r: Recorder) {
    r.record("hostCJK", "\u{4E2D}\u{6587} a".addingPercentEncoding(withAllowedCharacters: .urlHostAllowed))
    r.record("fragment", "a b#c?d/e[f]%g".addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed))
    r.record("queryPlus", "x + y & z=1".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed))
    r.record("user", "me:you@h/p;q".addingPercentEncoding(withAllowedCharacters: .urlUserAllowed))
    r.record("password", "a:b@c/d;e".addingPercentEncoding(withAllowedCharacters: .urlPasswordAllowed))
    r.record("path", "a b/c?d".addingPercentEncoding(withAllowedCharacters: .urlPathAllowed))
}
