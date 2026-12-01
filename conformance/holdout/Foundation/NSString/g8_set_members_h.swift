// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g8_set_members_h(_ r: Recorder) {
    let s: Set<NSRange> = [NSRange(location: 4, length: 0), NSRange(location: 4, length: 0), NSRange(location: 0, length: 4)]
    r.record("count", s.count)
}
