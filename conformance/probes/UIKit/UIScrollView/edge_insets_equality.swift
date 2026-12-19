// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_insets_equality(_ r: Recorder) {
    let a = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    let variants = [UIEdgeInsets(top: 11, left: 20, bottom: 30, right: 40), UIEdgeInsets(top: 10, left: 21, bottom: 30, right: 40), UIEdgeInsets(top: 10, left: 20, bottom: 31, right: 40), UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 41)]
    r.record("equal", variants.map { $0 == a })
    r.record("function", variants.map { UIEdgeInsetsEqualToEdgeInsets($0, a) })
    r.record("signedZero", UIEdgeInsets(top: -0.0, left: 0, bottom: 0, right: 0) == .zero)
    let nan = UIEdgeInsets(top: .nan, left: 0, bottom: 0, right: 0)
    r.record("nan", nan == nan)
}
