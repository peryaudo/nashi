// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_percent_sign(_ r: Recorder) {
    r.record("value", "100%25 %zz".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed))
}
