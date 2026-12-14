// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bitmap_equality_zero_supplementary_plane(_ r: Recorder) {
    var bmp = Data(repeating: 0, count: 8192)
    bmp[0x61 / 8] = 1 << (0x61 % 8)
    var extended = bmp
    extended.append(1)
    extended.append(Data(repeating: 0, count: 8192))

    let left = CharacterSet(bitmapRepresentation: bmp)
    let right = CharacterSet(bitmapRepresentation: extended)

    var leftHasher = Hasher()
    var rightHasher = leftHasher
    left.hash(into: &leftHasher)
    right.hash(into: &rightHasher)

    r.record("equal", left == right)
    r.record("equalHash", leftHasher.finalize() == rightHasher.finalize())
}
