// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_init_location_length(_ r: Recorder) {
    let f: (Int, Int) -> NSRange = NSRange.init(location:length:)
    _ = f
    r.record("compiled", true)
}
