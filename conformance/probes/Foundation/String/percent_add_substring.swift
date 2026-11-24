// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_substring(_ r: Recorder) {
    let slice = "skip a b".dropFirst(5)
    r.record("value", slice.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed))
}
