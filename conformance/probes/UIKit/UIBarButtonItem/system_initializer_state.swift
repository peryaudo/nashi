// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Receiver: NSObject {
    @objc func fire() {}
}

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
func probe_UIKit_UIBarButtonItem_system_initializer_state(_ r: Recorder) {
    let receiver = Receiver()
    let item = UIBarButtonItem(barButtonSystemItem: .save, target: receiver, action: #selector(Receiver.fire))
    button(r, "item", item)
    r.record("enabled", item.isEnabled)
    r.record("tag", item.tag)
    r.record("sameTarget", item.target === receiver)
    r.record("sameAction", item.action == #selector(Receiver.fire))
}
