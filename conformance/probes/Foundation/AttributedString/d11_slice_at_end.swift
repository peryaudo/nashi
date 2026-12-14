// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d11_slice_at_end(_ r: Recorder) {
    let value = AttributedString("abc")
    let slice = value[value.endIndex..<value.endIndex]
    r.record("text", String(slice.characters))
    r.record("startsAtEnd", slice.startIndex == value.endIndex)
    r.record("endsAtEnd", slice.endIndex == value.endIndex)
}
