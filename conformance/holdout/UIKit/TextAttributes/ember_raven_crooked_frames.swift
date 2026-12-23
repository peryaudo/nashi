// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_ember_raven_crooked_frames(_ r: Recorder) {
    let a = NSTextAttachment()
    a.bounds = CGRect(x: 8, y: -2, width: -1, height: 40)
    r.record("origin", a.bounds.origin)
    r.record("width", a.bounds.size.width)
    r.record("height", a.bounds.size.height)
}
