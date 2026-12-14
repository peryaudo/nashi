// SPDX-License-Identifier: Apache-2.0
// U2: init(rawValue:) in and around the range of the cases.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_countStyle_init_rawValue(_ r: Recorder) {
    let raws = [-1, 0, 1, 2, 3, 4, Int.max]
    r.record("made", raws.map { ByteCountFormatter.CountStyle(rawValue: $0)?.rawValue })
}
