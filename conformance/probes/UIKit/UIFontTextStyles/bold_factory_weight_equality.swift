// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_bold_factory_weight_equality(_ r: Recorder) {
    let font = UIFont.boldSystemFont(ofSize: 17)
    let weights: [UIFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    r.record("equal", weights.map { UIFont.systemFont(ofSize: 17, weight: $0) == font })
}
