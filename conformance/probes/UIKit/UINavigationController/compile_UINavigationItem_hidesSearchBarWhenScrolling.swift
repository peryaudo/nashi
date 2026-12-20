// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_hidesSearchBarWhenScrolling(_ r: Recorder) {
    let _: (UINavigationItem) -> Bool = { $0.hidesSearchBarWhenScrolling }
    let _: (UINavigationItem, Bool) -> Void = { $0.hidesSearchBarWhenScrolling = $1 }
    r.record("compiled", true)
}
