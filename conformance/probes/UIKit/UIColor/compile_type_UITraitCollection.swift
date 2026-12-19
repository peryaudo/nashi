// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_type_UITraitCollection(_ r: Recorder) {
    let _: UITraitCollection.Type = UITraitCollection.self
    r.record("compiled", true)
}
