// SPDX-License-Identifier: Apache-2.0
// C3: NSMutableData(): length.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c3_nsmutabledata_empty(_ r: Recorder) {
    r.record("length", NSMutableData().length)
}
