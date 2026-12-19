// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit
import Symbols
@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_removeAllSymbolEffects(_ r: Recorder) {
    let _: (UIImageView, SymbolEffectOptions, Bool) -> Void = { $0.removeAllSymbolEffects(options: $1, animated: $2) }
    r.record("compiled", true)
}
