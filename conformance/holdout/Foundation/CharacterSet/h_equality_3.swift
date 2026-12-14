// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_equality_3(_ r: Recorder) {
    let left = CharacterSet(charactersIn: "xy")
    let right = CharacterSet(charactersIn: "x"..."y")
    let bitmapCopy = CharacterSet(bitmapRepresentation: left.bitmapRepresentation)
    r.record("equal", left == right)
    r.record("equalHash", left.hashValue == right.hashValue)
    r.record("distinctCount", Set([left, right, bitmapCopy]).count)
}
