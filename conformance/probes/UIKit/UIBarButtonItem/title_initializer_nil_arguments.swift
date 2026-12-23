// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private func common(_ r: Recorder, _ k: String, _ item: UIBarItem) {
    r.record(k + ".title", item.title)
    r.record(k + ".hasImage", item.image != nil)
    r.record(k + ".hasLandscape", item.landscapeImagePhone != nil)
    r.record(k + ".hasLarge", item.largeContentSizeImage != nil)
    r.record(k + ".enabled", item.isEnabled)
    r.record(k + ".tag", item.tag)
    for (name, i) in [("insets", item.imageInsets), ("landscapeInsets", item.landscapeImagePhoneInsets), ("largeInsets", item.largeContentSizeImageInsets)] {
        r.record(k + "." + name, [i.top, i.left, i.bottom, i.right])
    }
}

@MainActor
private func button(_ r: Recorder, _ k: String, _ item: UIBarButtonItem) {
    r.record(k + ".style", item.style.rawValue)
    r.record(k + ".width", item.width)
    r.record(k + ".selected", item.isSelected)
    r.record(k + ".hidden", item.isHidden)
    r.record(k + ".hasTint", item.tintColor != nil)
    r.record(k + ".titlesNil", item.possibleTitles == nil)
    r.record(k + ".titlesCount", item.possibleTitles?.count)
    r.record(k + ".hasCustomView", item.customView != nil)
    r.record(k + ".hasTarget", item.target != nil)
    r.record(k + ".hasAction", item.action != nil)
    r.record(k + ".changesSelection", item.changesSelectionAsPrimaryAction)
    r.record(k + ".symbolAnimation", item.isSymbolAnimationEnabled)
    r.record(k + ".hasBadge", item.badge != nil)
    r.record(k + ".hasGroup", item.buttonGroup != nil)
    r.record(k + ".hidesShared", item.hidesSharedBackground)
    r.record(k + ".shares", item.sharesBackground)
    r.record(k + ".identifier", item.identifier)
}

@MainActor
func probe_UIKit_UIBarButtonItem_title_initializer_nil_arguments(_ r: Recorder) {
    let item = UIBarButtonItem(title: nil, style: .prominent, target: nil, action: nil)
    common(r, "item", item)
    button(r, "item", item)
    let empty = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
    r.record("emptyTitle", empty.title)
    let bordered = UIBarButtonItem(title: "B", style: .bordered, target: nil, action: nil)
    r.record("borderedStyle", bordered.style.rawValue)
}
