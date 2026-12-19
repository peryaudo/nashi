// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit
import Symbols
@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_setSymbolImage(_ r: Recorder) {
    func check<E: ContentTransitionSymbolEffect & SymbolEffect>(_ view: UIImageView, _ effect: E, _ options: SymbolEffectOptions, _ animated: Bool, _ completion: UISymbolEffectCompletion?) {
        view.setSymbolImage(UIImage(), contentTransition: effect, options: options, completion: completion)
    }
    r.record("compiled", true)
}
