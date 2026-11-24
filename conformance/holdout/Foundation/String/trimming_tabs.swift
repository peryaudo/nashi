// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_tabs(_ r: Recorder) {
    r.record("value", "\t\tword\t".trimmingCharacters(in: .whitespaces))
}
