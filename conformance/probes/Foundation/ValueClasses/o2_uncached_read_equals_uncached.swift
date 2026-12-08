// SPDX-License-Identifier: Apache-2.0
// O2: NSData.ReadingOptions.uncachedRead == .uncached.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o2_uncached_read_equals_uncached(_ r: Recorder) {
    r.record("equal", NSData.ReadingOptions.uncachedRead == NSData.ReadingOptions.uncached)
}
