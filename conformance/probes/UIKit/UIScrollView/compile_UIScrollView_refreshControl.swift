// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_refreshControl(_ r: Recorder) {
    let _: (UIScrollView) -> UIRefreshControl? = { $0.refreshControl }
    let _: (UIScrollView, UIRefreshControl?) -> Void = { $0.refreshControl = $1 }
    r.record("compiled", true)
}
