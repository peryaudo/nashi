// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_query(_ r: Recorder) {
    r.record("value", "a b&c=d/e?f#g".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed))
}
