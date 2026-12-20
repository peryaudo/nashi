// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIRefreshControl_compile_UIRefreshControl(_ r: Recorder) {
    let _: (UIRefreshControl) -> UIControl = { $0 }
    let _: () -> UIRefreshControl = { UIRefreshControl() }
    let _: (UIRefreshControl) -> UIColor? = { $0.tintColor }
    let _: (UIRefreshControl, UIColor?) -> Void = { $0.tintColor = $1 }
    let _: (UIRefreshControl) -> NSAttributedString? = { $0.attributedTitle }
    let _: (UIRefreshControl, NSAttributedString?) -> Void = { $0.attributedTitle = $1 }
    let _: (UIRefreshControl) -> Void = { $0.beginRefreshing() }
    let _: (UIRefreshControl) -> Void = { $0.endRefreshing() }
    let _: (UIRefreshControl) -> Bool = { $0.isRefreshing }
    r.record("compiled", true)
}
