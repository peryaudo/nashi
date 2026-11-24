// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_empty(_ r: Recorder) {
    r.record("bothEmpty", "".compare("").rawValue)
    r.record("emptyFirst", "".compare("a").rawValue)
}
