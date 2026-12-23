// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_identifier_invalid(_ r: Recorder) {
    r.record("invalidRaw", UIBackgroundTaskIdentifier.invalid.rawValue)
}
