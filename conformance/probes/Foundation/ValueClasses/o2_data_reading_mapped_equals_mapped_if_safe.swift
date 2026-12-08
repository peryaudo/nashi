// SPDX-License-Identifier: Apache-2.0
// O2: NSData.ReadingOptions.dataReadingMapped == .mappedIfSafe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o2_data_reading_mapped_equals_mapped_if_safe(_ r: Recorder) {
    r.record("equal", NSData.ReadingOptions.dataReadingMapped == NSData.ReadingOptions.mappedIfSafe)
}
