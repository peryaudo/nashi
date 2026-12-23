// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_violet_orchard_sunken_edges(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: -CGFloat.infinity, height: CGFloat.nan)
    shadow.shadowBlurRadius = -0.25
    r.record("offset", shadow.shadowOffset)
    r.record("blur", shadow.shadowBlurRadius)
}
