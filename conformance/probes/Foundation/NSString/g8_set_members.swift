// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g8_set_members(_ r: Recorder) {
    let s: Set<NSRange> = [NSRange(location: 1, length: 2), NSRange(location: 1, length: 2), NSRange(location: 2, length: 1)]
    r.record("count", s.count)
}
