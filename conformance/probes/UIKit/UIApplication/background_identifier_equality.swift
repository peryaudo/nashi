// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_identifier_equality(_ r: Recorder) {
    let a = UIBackgroundTaskIdentifier(rawValue: 7)
    let b = UIBackgroundTaskIdentifier(rawValue: 7)
    let c = UIBackgroundTaskIdentifier(rawValue: 8)
    r.record("equal", a == b)
    r.record("unequal", a == c)
    r.record("equalHashes", a.hashValue == b.hashValue)
    r.record("setCount", Set([a, b, c]).count)
}
