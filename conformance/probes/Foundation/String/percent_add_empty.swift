// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_empty(_ r: Recorder) {
    r.record("value", "".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed))
}
