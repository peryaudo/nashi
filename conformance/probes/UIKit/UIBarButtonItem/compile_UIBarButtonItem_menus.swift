// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_menus(_ r: Recorder) {
    let _: (String?, UIImage?, UIAction?, UIMenu?) -> UIBarButtonItem = { UIBarButtonItem(title: $0, image: $1, primaryAction: $2, menu: $3) }
    let _: (UIBarButtonItem.SystemItem, UIAction?, UIMenu?) -> UIBarButtonItem = { UIBarButtonItem(systemItem: $0, primaryAction: $1, menu: $2) }
    let _: (String?, UIImage?, AnyObject?, Selector?, UIMenu?) -> UIBarButtonItem = {
        UIBarButtonItem(title: $0, image: $1, target: $2, action: $3, menu: $4)
    }
    let _: (UIBarButtonItem) -> UIAction? = { $0.primaryAction }
    let _: (UIBarButtonItem, UIAction?) -> Void = { $0.primaryAction = $1 }
    let _: (UIBarButtonItem) -> UIMenu? = { $0.menu }
    let _: (UIBarButtonItem, UIMenu?) -> Void = { $0.menu = $1 }
    let _: (UIBarButtonItem) -> UIContextMenuConfiguration.ElementOrder = { $0.preferredMenuElementOrder }
    let _: (UIBarButtonItem, UIContextMenuConfiguration.ElementOrder) -> Void = { $0.preferredMenuElementOrder = $1 }
    let _: (UIBarButtonItem) -> UIMenuElement? = { $0.menuRepresentation }
    let _: (UIBarButtonItem, UIMenuElement?) -> Void = { $0.menuRepresentation = $1 }
    r.record("compiled", true)
}
