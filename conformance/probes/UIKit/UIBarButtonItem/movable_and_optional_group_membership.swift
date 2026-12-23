// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_movable_and_optional_group_membership(_ r: Recorder) {
    let item = UIBarButtonItem(title: "G", style: .plain, target: nil, action: nil)
    let movable = item.creatingMovableGroup(customizationIdentifier: "m")
    r.record("movable", item.buttonGroup === movable)
    let optional = item.creatingOptionalGroup(customizationIdentifier: "o")
    r.record("optional", item.buttonGroup === optional)
    let off = item.creatingOptionalGroup(customizationIdentifier: "p", isInDefaultCustomization: false)
    r.record("notDefault", item.buttonGroup === off)
    r.record("title", item.title)
    withExtendedLifetime((movable, optional, off)) {}
}
