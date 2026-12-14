// SPDX-License-Identifier: Apache-2.0
// U47: Does the failable initializer preserve unnamed values next to both signed limits?
import Foundation
import ProbeKit

func probe_Foundation_FileManager_URLRelationship_raw_near_extremes(_ r: Recorder) {
    r.record("nearMinimum", FileManager.URLRelationship(rawValue: Int.min + 1)?.rawValue)
    r.record("nearMaximum", FileManager.URLRelationship(rawValue: Int.max - 1)?.rawValue)
}
