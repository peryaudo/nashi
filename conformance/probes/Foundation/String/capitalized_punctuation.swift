// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_punctuation(_ r: Recorder) {
    r.record("apostrophe", "it's o'neil".capitalized)
    r.record("hyphen", "well-known".capitalized)
    r.record("period", "a.b example.com".capitalized)
    r.record("underscore", "foo_bar".capitalized)
    r.record("slash", "either/or".capitalized)
    r.record("parenthesis", "(inside) [bracket]".capitalized)
}
