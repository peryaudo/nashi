// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_substring(_ r: Recorder) {
    let slice = "hello world".dropFirst(2)
    r.record("value", slice.capitalized)
}
