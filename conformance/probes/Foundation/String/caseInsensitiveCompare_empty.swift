// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_empty(_ r: Recorder) {
    r.record("bothEmpty", "".caseInsensitiveCompare("").rawValue)
    r.record("emptyFirst", "".caseInsensitiveCompare("a").rawValue)
    r.record("emptySecond", "a".caseInsensitiveCompare("").rawValue)
}
