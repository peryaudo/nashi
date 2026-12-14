// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_equality_0(_ r: Recorder) {
    let left = CharacterSet(charactersIn: "ab")
    let right = CharacterSet(charactersIn: "a"..."b")
    let bitmapCopy = CharacterSet(bitmapRepresentation: left.bitmapRepresentation)
    r.record("equal", left == right)
    r.record("equalHash", left.hashValue == right.hashValue)
    r.record("distinctCount", Set([left, right, bitmapCopy]).count)
}
