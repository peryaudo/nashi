// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TextAttributesShadowSubclass: NSShadow {
    var tag = 0
}

func probe_UIKit_TextAttributes_shadow_copy_of_subclass(_ r: Recorder) {
    let shadow = TextAttributesShadowSubclass()
    shadow.shadowBlurRadius = 5
    shadow.tag = 12
    let copy = shadow.copy() as AnyObject
    r.record("same", copy === shadow)
    r.record("isSubclass", copy is TextAttributesShadowSubclass)
    r.record("blur", (copy as? NSShadow)?.shadowBlurRadius)
    r.record("tag", (copy as? TextAttributesShadowSubclass)?.tag)
}
