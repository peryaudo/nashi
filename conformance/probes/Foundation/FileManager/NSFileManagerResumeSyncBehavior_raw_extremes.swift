// SPDX-License-Identifier: Apache-2.0
// U47: Does the failable initializer preserve both limits of its signed raw type?
import Foundation
import ProbeKit

func probe_Foundation_FileManager_NSFileManagerResumeSyncBehavior_raw_extremes(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        r.record("minimum", NSFileManagerResumeSyncBehavior(rawValue: Int.min)?.rawValue)
        r.record("maximum", NSFileManagerResumeSyncBehavior(rawValue: Int.max)?.rawValue)
    }
}
