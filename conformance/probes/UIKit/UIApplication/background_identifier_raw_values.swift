// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_identifier_raw_values(_ r: Recorder) {
    let inputs = [0, 1, -1, Int.max, Int.min]
    r.record("readBack", inputs.map { UIBackgroundTaskIdentifier(rawValue: $0).rawValue })
}
