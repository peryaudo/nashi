// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func recordItem(_ r: Recorder, _ key: String, _ item: UINavigationItem) {
    r.record(key + ".title", item.title)
    r.record(key + ".large", item.largeTitleDisplayMode.rawValue)
    r.record(key + ".backTitle", item.backButtonTitle)
    r.record(key + ".backMode", item.backButtonDisplayMode.rawValue)
    r.record(key + ".hidden", item.hidesBackButton)
}

@MainActor
func probe_UIKit_UINavigationController_item_defaults(_ r: Recorder) {
    recordItem(r, "explicit", UINavigationItem(title: "Station"))
    recordItem(r, "controller", UIViewController().navigationItem)
}
