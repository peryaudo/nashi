// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_identifier_unwritten_views(_ r: Recorder) {
    let views: [(String, UIView)] = [
        ("view", UIView()), ("imageView", UIImageView()), ("imageViewWithImage", UIImageView(image: UIImage())),
        ("label", UILabel())
    ]
    for (label, view) in views { r.record(label, view.accessibilityIdentifier as Any?) }
}
