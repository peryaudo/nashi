// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_properties(_ r: Recorder) {
    let _: (UIBarButtonItem) -> UIView? = { $0.customView }
    let _: (UIBarButtonItem, UIView?) -> Void = { $0.customView = $1 }
    let _: (UIBarButtonItem) -> Bool = { $0.changesSelectionAsPrimaryAction }
    let _: (UIBarButtonItem, Bool) -> Void = { $0.changesSelectionAsPrimaryAction = $1 }
    let _: (UIBarButtonItem) -> Selector? = { $0.action }
    let _: (UIBarButtonItem, Selector?) -> Void = { $0.action = $1 }
    let _: (UIBarButtonItem) -> AnyObject? = { $0.target }
    let _: (UIBarButtonItem, AnyObject?) -> Void = { $0.target = $1 }
    let _: (UIBarButtonItem) -> UIBarButtonItem.Style = { $0.style }
    let _: (UIBarButtonItem, UIBarButtonItem.Style) -> Void = { $0.style = $1 }
    let _: (UIBarButtonItem) -> UIColor? = { $0.tintColor }
    let _: (UIBarButtonItem, UIColor?) -> Void = { $0.tintColor = $1 }
    let _: (UIBarButtonItem) -> Bool = { $0.isHidden }
    let _: (UIBarButtonItem, Bool) -> Void = { $0.isHidden = $1 }
    let _: (UIBarButtonItem) -> Bool = { $0.isSelected }
    let _: (UIBarButtonItem, Bool) -> Void = { $0.isSelected = $1 }
    let _: (UIBarButtonItem) -> CGFloat = { $0.width }
    let _: (UIBarButtonItem, CGFloat) -> Void = { $0.width = $1 }
    let _: (UIBarButtonItem) -> Set<String>? = { $0.possibleTitles }
    let _: (UIBarButtonItem, Set<String>?) -> Void = { $0.possibleTitles = $1 }
    let _: (UIBarButtonItem) -> Bool = { $0.isSymbolAnimationEnabled }
    let _: (UIBarButtonItem, Bool) -> Void = { $0.isSymbolAnimationEnabled = $1 }
    let _: (UIBarButtonItem) -> UIBarButtonItem.Badge? = { $0.badge }
    let _: (UIBarButtonItem, UIBarButtonItem.Badge?) -> Void = { $0.badge = $1 }
    let _: (UIBarButtonItem) -> Bool = { $0.hidesSharedBackground }
    let _: (UIBarButtonItem, Bool) -> Void = { $0.hidesSharedBackground = $1 }
    let _: (UIBarButtonItem) -> Bool = { $0.sharesBackground }
    let _: (UIBarButtonItem, Bool) -> Void = { $0.sharesBackground = $1 }
    let _: (UIBarButtonItem) -> String? = { $0.identifier }
    let _: (UIBarButtonItem, String?) -> Void = { $0.identifier = $1 }
    let _: (UIBarButtonItem) -> UIBarButtonItemGroup? = { $0.buttonGroup }
    let _: (UIBarButtonItem) -> UIBarButtonItemGroup = { $0.creatingFixedGroup() }
    let _: (UIBarButtonItem, String) -> UIBarButtonItemGroup = { $0.creatingMovableGroup(customizationIdentifier: $1) }
    let _: (UIBarButtonItem, String) -> UIBarButtonItemGroup = { $0.creatingOptionalGroup(customizationIdentifier: $1) }
    let _: (UIBarButtonItem, String, Bool) -> UIBarButtonItemGroup = {
        $0.creatingOptionalGroup(customizationIdentifier: $1, isInDefaultCustomization: $2)
    }
    let _: (UIBarButtonItem, UIBarMetrics) -> CGFloat = { $0.backgroundVerticalPositionAdjustment(for: $1) }
    let _: (UIBarButtonItem, CGFloat, UIBarMetrics) -> Void = { $0.setBackgroundVerticalPositionAdjustment($1, for: $2) }
    let _: (UIBarButtonItem, UIBarMetrics) -> CGFloat = { $0.backButtonBackgroundVerticalPositionAdjustment(for: $1) }
    let _: (UIBarButtonItem, CGFloat, UIBarMetrics) -> Void = { $0.setBackButtonBackgroundVerticalPositionAdjustment($1, for: $2) }
    r.record("compiled", true)
}
