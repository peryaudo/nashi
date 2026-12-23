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
}
