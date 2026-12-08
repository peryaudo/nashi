// SPDX-License-Identifier: Apache-2.0
// C3: NSData(): length.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c3_nsdata_empty(_ r: Recorder) {
    r.record("length", NSData().length)
}
