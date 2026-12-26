// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ForwardingView: UIView {
    var inherited: [Bool] = []
    override func accessibilityActivate() -> Bool {
        inherited.append(super.accessibilityActivate())
        return inherited.count > 1
    }
}

private final class ForwardingLayer: CALayer {
    var inherited: [Bool] = []
    override func accessibilityActivate() -> Bool {
        inherited.append(super.accessibilityActivate())
        return inherited.count == 1
    }
}

private final class ForwardingControl: UIControl {
    var inherited: [Bool] = []
    override func accessibilityActivate() -> Bool {
        inherited.append(super.accessibilityActivate())
        return true
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_activate_override_calling_inherited(_ r: Recorder) {
    let view = ForwardingView()
    let control = ForwardingControl()
    let layer = ForwardingLayer()
    let objects: [(String, NSObject)] = [("view", view), ("control", control), ("layer", layer)]
    for (key, object) in objects {
        r.record(key + ".first", object.accessibilityActivate())
        r.record(key + ".second", object.accessibilityActivate())
    }
    r.record("viewInherited", view.inherited)
    r.record("controlInherited", control.inherited)
    r.record("layerInherited", layer.inherited)
}
