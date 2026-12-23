// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_state_styling(_ r: Recorder) {
    let _: (UIBarItem, [NSAttributedString.Key: Any]?, UIControl.State) -> Void = { $0.setTitleTextAttributes($1, for: $2) }
    let _: (UIBarItem, UIControl.State) -> [NSAttributedString.Key: Any]? = { $0.titleTextAttributes(for: $1) }
    let _: (UIBarButtonItem, UIControl.State, UIBarMetrics) -> UIImage? = { $0.backgroundImage(for: $1, barMetrics: $2) }
    let _: (UIBarButtonItem, UIImage?, UIControl.State, UIBarMetrics) -> Void = { $0.setBackgroundImage($1, for: $2, barMetrics: $3) }
    let _: (UIBarButtonItem, UIControl.State, UIBarButtonItem.Style, UIBarMetrics) -> UIImage? = {
        $0.backgroundImage(for: $1, style: $2, barMetrics: $3)
    }
    let _: (UIBarButtonItem, UIImage?, UIControl.State, UIBarButtonItem.Style, UIBarMetrics) -> Void = {
        $0.setBackgroundImage($1, for: $2, style: $3, barMetrics: $4)
    }
    let _: (UIBarButtonItem, UIControl.State, UIBarMetrics) -> UIImage? = { $0.backButtonBackgroundImage(for: $1, barMetrics: $2) }
    let _: (UIBarButtonItem, UIImage?, UIControl.State, UIBarMetrics) -> Void = { $0.setBackButtonBackgroundImage($1, for: $2, barMetrics: $3) }
    let _: (UIBarButtonItem, UIBarMetrics) -> UIOffset = { $0.titlePositionAdjustment(for: $1) }
    let _: (UIBarButtonItem, UIOffset, UIBarMetrics) -> Void = { $0.setTitlePositionAdjustment($1, for: $2) }
    let _: (UIBarButtonItem, UIBarMetrics) -> UIOffset = { $0.backButtonTitlePositionAdjustment(for: $1) }
    let _: (UIBarButtonItem, UIOffset, UIBarMetrics) -> Void = { $0.setBackButtonTitlePositionAdjustment($1, for: $2) }
    r.record("compiled", true)
}
