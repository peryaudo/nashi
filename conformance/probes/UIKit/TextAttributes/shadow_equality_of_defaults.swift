// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_equality_of_defaults(_ r: Recorder) {
    let first = NSShadow()
    let second = NSShadow()
    r.record("identical", first === second)
    r.record("equal", first == second)
    r.record("hashEqual", first.hash == second.hash)
    r.record("setCount", Set([first, second]).count)
    let restored = NSShadow()
    restored.shadowColor = NSShadow().shadowColor
    r.record("defaultColorSet", restored == NSShadow())
    r.record("defaultColorSet.hashEqual", restored.hash == NSShadow().hash)
    let none = NSShadow()
    none.shadowColor = nil
    let red = NSShadow()
    red.shadowColor = UIColor.red
    r.record("nilAgainstNew", none.isEqual(NSShadow()))
    r.record("nilAgainstRed", none.isEqual(red))
    r.record("redAgainstNil", red.isEqual(none))
}
