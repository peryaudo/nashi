// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func dump(_ r: Recorder, _ key: String, _ o: NSObject) {
    r.record(key + ".element", o.isAccessibilityElement)
    r.record(key + ".label", o.accessibilityLabel)
    r.record(key + ".value", o.accessibilityValue)
    r.record(key + ".hint", o.accessibilityHint)
    r.record(key + ".traits", o.accessibilityTraits.rawValue)
    let f = o.accessibilityFrame
    r.record(key + ".frame", [Double(f.origin.x), Double(f.origin.y), Double(f.width), Double(f.height)], as: .geometry)
    let list = o.accessibilityElements
    r.record(key + ".elementsIsNil", list == nil)
    r.record(key + ".elementsCount", list?.count ?? -1)
}

@MainActor
func probe_UIKit_ObjectAccessibility_writes_on_framework_objects(_ r: Recorder) {
    let item = UINavigationItem(title: "Archive")
    let color = UIColor(red: 0.5, green: 0.25, blue: 0.125, alpha: 1)
    let controller = UIViewController()
    item.accessibilityLabel = "Folder"
    item.accessibilityValue = "12 unread"
    item.accessibilityFrame = CGRect(x: 100.25, y: 200.5, width: -10, height: 0)
    color.accessibilityHint = "Picks the tint"
    color.accessibilityTraits = [.image, .summaryElement]
    color.isAccessibilityElement = true
    controller.accessibilityLabel = "Editor"
    controller.accessibilityHint = "Edits a note"
    controller.isAccessibilityElement = true
    let layer = CALayer()
    layer.accessibilityLabel = "Badge"
    layer.accessibilityValue = "8 new"
    layer.accessibilityHint = "Shows the list"
    layer.accessibilityTraits = [.link, .header]
    layer.accessibilityFrame = CGRect(x: 15, y: -2.5, width: 70, height: 25)
    layer.isAccessibilityElement = true
    dump(r, "layer", layer)
    layer.accessibilityValue = nil
    layer.accessibilityLabel = ""
    dump(r, "layerAgain", layer)
    dump(r, "item", item)
    dump(r, "color", color)
    dump(r, "controller", controller)
    r.record("itemTitle", item.title)
    r.record("controllerTitle", controller.title)
}
