// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_substring(_ r: Recorder) {
    let slice = "__na\u{EF}ve__".dropFirst(2).dropLast(2)
    r.record("value", slice.applyingTransform(.stripDiacritics, reverse: false))
}
