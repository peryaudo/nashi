// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_quotes(_ r: Recorder) {
    r.record("quote", "say \"hi\" don't".capitalized)
    r.record("comma", "one,two;three".capitalized)
}
