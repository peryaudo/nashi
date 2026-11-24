// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_host(_ r: Recorder) {
    r.record("value", "ex ample.com:80/p".addingPercentEncoding(withAllowedCharacters: .urlHostAllowed))
}
