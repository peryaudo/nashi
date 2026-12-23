// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_jasper_ferry_resting(_ r: Recorder) {
    for name in ["photo", "waveform"] {
        let image = UIImage(systemName: name)!
        let c = UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)
        let applied = image.applyingSymbolConfiguration(c)!
        r.record(name, [applied === image, applied == UIImage(systemName: name, withConfiguration: c),
                        applied.applyingSymbolConfiguration(c) === applied, image.symbolConfiguration == .unspecified])
    }
}
