// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g10_decode_short_throws_h(_ r: Recorder) {
    let bad = try? JSONDecoder().decode([NSRange].self, from: Data("[[8]]".utf8))
    r.record("throws", bad == nil)
}
