// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_plus_and_space(_ r: Recorder) {
    r.record("value", "1 + 1 = 2".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed))
}
