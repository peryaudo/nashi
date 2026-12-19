// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_application_reflected_class(_ r: Recorder) {
    r.record("class", String(reflecting: type(of: UIApplication.shared)))
}
