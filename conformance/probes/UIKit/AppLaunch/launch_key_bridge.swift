// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_launch_key_bridge(_ r: Recorder) {
    let key = UIApplication.LaunchOptionsKey(rawValue: "sample")
    let dictionary = [key: "payload"] as NSDictionary
    r.record("value", dictionary["sample"] as? String)
    let back = dictionary as? [UIApplication.LaunchOptionsKey: String]
    r.record("roundTrip", back?[key])
}
