// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_substring_receiver(_ r: Recorder) {
    let slice = "zzbeta".dropFirst(2)
    r.record("value", slice.compare("alpha").rawValue)
    r.record("same", slice.compare("beta").rawValue)
}
