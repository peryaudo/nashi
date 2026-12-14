// SPDX-License-Identifier: Apache-2.0
// U46: Does the failable initializer preserve unnamed values in a gap and at the upper limit?
import Foundation
import ProbeKit

func probe_Foundation_FileManager_SearchPathDirectory_unnamed_raw_boundaries(_ r: Recorder) {
    r.record("gap", FileManager.SearchPathDirectory(rawValue: 24)?.rawValue)
    r.record("maximum", FileManager.SearchPathDirectory(rawValue: UInt.max)?.rawValue)
}
