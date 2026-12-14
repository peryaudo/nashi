// SPDX-License-Identifier: Apache-2.0
// U47: Does the failable initializer preserve both limits of its signed raw type?
import Foundation
import ProbeKit

func probe_Foundation_FileManager_URLRelationship_raw_extremes(_ r: Recorder) {
    r.record("minimum", FileManager.URLRelationship(rawValue: Int.min)?.rawValue)
    r.record("maximum", FileManager.URLRelationship(rawValue: Int.max)?.rawValue)
}
