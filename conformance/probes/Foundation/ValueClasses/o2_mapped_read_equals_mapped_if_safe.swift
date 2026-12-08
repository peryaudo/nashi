// SPDX-License-Identifier: Apache-2.0
// O2: NSData.ReadingOptions.mappedRead == .mappedIfSafe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o2_mapped_read_equals_mapped_if_safe(_ r: Recorder) {
    r.record("equal", NSData.ReadingOptions.mappedRead == NSData.ReadingOptions.mappedIfSafe)
}
