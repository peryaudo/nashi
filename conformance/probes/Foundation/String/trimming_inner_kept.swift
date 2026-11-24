// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_inner_kept(_ r: Recorder) {
    r.record("value", " a  b ".trimmingCharacters(in: .whitespaces))
}
