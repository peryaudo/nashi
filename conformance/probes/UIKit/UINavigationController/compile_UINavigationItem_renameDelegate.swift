// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_renameDelegate(_ r: Recorder) {
    let _: (UINavigationItem) -> (any UINavigationItemRenameDelegate)? = { $0.renameDelegate }
    let _: (UINavigationItem, (any UINavigationItemRenameDelegate)?) -> Void = { $0.renameDelegate = $1 }
    r.record("compiled", true)
}
