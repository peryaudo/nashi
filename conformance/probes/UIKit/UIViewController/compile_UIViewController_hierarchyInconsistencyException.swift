// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_hierarchyInconsistencyException(_ r: Recorder) {
    let _: () -> NSExceptionName = { UIViewController.hierarchyInconsistencyException }
    r.record("compiled", true)
}
