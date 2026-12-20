// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_equality(_ r: Recorder) {
    let a = UIFont.preferredFont(forTextStyle: .body)
    let b = UIFont.preferredFont(forTextStyle: .body)
    r.record("equal", a == b)
    r.record("hashEqual", a.hash == b.hash)
    r.record("differentStyle", a == UIFont.preferredFont(forTextStyle: .headline))
}
