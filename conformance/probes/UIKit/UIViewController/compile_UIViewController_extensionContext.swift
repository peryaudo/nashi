// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_extensionContext(_ r: Recorder) {
    let _: (UIViewController) -> NSExtensionContext? = { $0.extensionContext }
    r.record("compiled", true)
}
