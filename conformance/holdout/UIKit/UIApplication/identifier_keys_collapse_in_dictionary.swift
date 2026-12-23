// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_identifier_keys_collapse_in_dictionary(_ r: Recorder) {
    var table: [UIBackgroundTaskIdentifier: String] = [:]
    table[UIBackgroundTaskIdentifier(rawValue: 5)] = "first"
    table[UIBackgroundTaskIdentifier(rawValue: 9)] = "second"
    table[UIBackgroundTaskIdentifier(rawValue: 5)] = "third"
    r.record("count", table.count)
    r.record("underFive", table[UIBackgroundTaskIdentifier(rawValue: 5)])
    r.record("underInvalid", table[.invalid])
}
