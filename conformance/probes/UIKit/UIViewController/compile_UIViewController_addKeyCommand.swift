// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_addKeyCommand(_ r: Recorder) {
    let _: (UIViewController, UIKeyCommand) -> Void = { $0.addKeyCommand($1) }
    r.record("compiled", true)
}
