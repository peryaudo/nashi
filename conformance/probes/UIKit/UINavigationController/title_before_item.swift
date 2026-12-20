// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_title_before_item(_ r: Recorder) {
    let controller = UIViewController()
    controller.title = "Station"
    let item = controller.navigationItem
    r.record("initial", item.title)
    item.title = "Override"
    r.record("controller", controller.title)
    item.title = nil
    r.record("clearedItem", item.title)
    controller.title = "Next"
    r.record("updated", item.title)
    controller.title = nil
    r.record("clearedController", item.title)
    r.record("same", controller.navigationItem === item)
    r.record("loaded", controller.isViewLoaded)
}
