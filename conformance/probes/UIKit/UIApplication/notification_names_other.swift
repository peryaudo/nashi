// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_notification_names_other(_ r: Recorder) {
    r.record("names", [UIApplication.didBecomeActiveNotification.rawValue,
                       UIApplication.didFinishLaunchingNotification.rawValue,
                       UIApplication.didReceiveMemoryWarningNotification.rawValue,
                       UIApplication.significantTimeChangeNotification.rawValue])
}
