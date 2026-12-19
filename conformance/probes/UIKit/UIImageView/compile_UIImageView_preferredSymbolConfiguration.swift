// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_preferredSymbolConfiguration(_ r: Recorder) {
    let _: (UIImageView) -> UIImage.SymbolConfiguration? = { $0.preferredSymbolConfiguration }
    let _: (UIImageView, UIImage.SymbolConfiguration?) -> Void = { $0.preferredSymbolConfiguration = $1 }
    r.record("compiled", true)
}
