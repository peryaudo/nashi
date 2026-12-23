// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_notification_names_background(_ r: Recorder) {
    r.record("names", [UIApplication.didEnterBackgroundNotification.rawValue,
                       UIApplication.willEnterForegroundNotification.rawValue,
                       UIApplication.willResignActiveNotification.rawValue,
                       UIApplication.willTerminateNotification.rawValue])
}
