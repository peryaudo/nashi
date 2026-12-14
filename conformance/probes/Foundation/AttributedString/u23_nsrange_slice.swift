// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u23_nsrange_slice(_ r: Recorder) {
    let value = AttributedString("a🙂b")
    let sliceStart = value.index(afterCharacter: value.startIndex)
    let range = Range(NSRange(location: 0, length: 2), in: value[sliceStart...])
    let text = String(value.characters)
    r.record("hasRange", range != nil)
    r.record(
        "offsets",
        range.map { bounds in
            [bounds.lowerBound, bounds.upperBound].map { index in
                String.Index(index, within: text)?.samePosition(in: text.utf16).map {
                    text.utf16.distance(from: text.utf16.startIndex, to: $0)
                }
            }
        })
}
