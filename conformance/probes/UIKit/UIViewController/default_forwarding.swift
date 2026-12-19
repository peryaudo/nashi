// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_default_forwarding(_ r: Recorder) {
    r.record("forward", UIViewController().shouldAutomaticallyForwardAppearanceMethods)
}
