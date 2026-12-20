// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_equality(_ r: Recorder) {
    let a = UIFont.systemFont(ofSize: 17, weight: .medium)
    let b = UIFont.systemFont(ofSize: 17, weight: .medium)
    r.record("equal", a == b)
    r.record("hashEqual", a.hash == b.hash)
    r.record("differentSize", a == UIFont.systemFont(ofSize: 18, weight: .medium))
    r.record("differentWeight", a == UIFont.systemFont(ofSize: 17, weight: .bold))
}
