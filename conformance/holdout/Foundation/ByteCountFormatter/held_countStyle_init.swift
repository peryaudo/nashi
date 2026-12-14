// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) of CountStyle with other values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_countStyle_init(_ r: Recorder) {
    let raws = [Int.min, -2, 3, 0, 5, 256]
    r.record("made", raws.map { ByteCountFormatter.CountStyle(rawValue: $0)?.rawValue })
}
