// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_initializers(_ r: Recorder) {
    let _: (NSCoder) -> UIBarButtonItem? = { UIBarButtonItem(coder: $0) }
    let _: (String?, UIBarButtonItem.Style, Any?, Selector?) -> UIBarButtonItem = { UIBarButtonItem(title: $0, style: $1, target: $2, action: $3) }
    let _: (UIImage?, UIBarButtonItem.Style, Any?, Selector?) -> UIBarButtonItem = { UIBarButtonItem(image: $0, style: $1, target: $2, action: $3) }
    let _: (UIImage?, UIImage?, UIBarButtonItem.Style, Any?, Selector?) -> UIBarButtonItem = {
        UIBarButtonItem(image: $0, landscapeImagePhone: $1, style: $2, target: $3, action: $4)
    }
    let _: (UIBarButtonItem.SystemItem, Any?, Selector?) -> UIBarButtonItem = { UIBarButtonItem(barButtonSystemItem: $0, target: $1, action: $2) }
    let _: (UIView) -> UIBarButtonItem = { UIBarButtonItem(customView: $0) }
    let _: (CGFloat) -> UIBarButtonItem = { UIBarButtonItem.fixedSpace($0) }
    let _: () -> UIBarButtonItem = { UIBarButtonItem.fixedSpace() }
    let _: () -> UIBarButtonItem = { UIBarButtonItem.flexibleSpace() }
    r.record("compiled", true)
}
