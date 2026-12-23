// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_unusual_identifier_numbers_survive(_ r: Recorder) {
    let inputs = [42, -99, 1 << 40, Int.max - 1, Int.min + 1]
    let made = inputs.map { UIBackgroundTaskIdentifier(rawValue: $0) }
    r.record("readBack", made.map(\.rawValue))
    r.record("equalsInvalid", made.map { $0 == .invalid })
}
