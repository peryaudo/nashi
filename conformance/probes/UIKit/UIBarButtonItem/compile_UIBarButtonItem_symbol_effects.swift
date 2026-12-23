// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit
import Symbols

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_symbol_effects(_ r: Recorder) {
    func addIndefinite<E: IndefiniteSymbolEffect & SymbolEffect>(_ item: UIBarButtonItem, _ effect: E, _ options: SymbolEffectOptions, _ animated: Bool) {
        item.addSymbolEffect(effect, options: options, animated: animated)
        item.removeSymbolEffect(ofType: effect, options: options, animated: animated)
    }
    func addDiscrete<E: DiscreteSymbolEffect & SymbolEffect>(_ item: UIBarButtonItem, _ effect: E, _ options: SymbolEffectOptions, _ animated: Bool) {
        item.addSymbolEffect(effect, options: options, animated: animated)
        item.removeSymbolEffect(ofType: effect, options: options, animated: animated)
    }
    func addBoth<E: DiscreteSymbolEffect & IndefiniteSymbolEffect & SymbolEffect>(_ item: UIBarButtonItem, _ effect: E, _ options: SymbolEffectOptions, _ animated: Bool) {
        item.addSymbolEffect(effect, options: options, animated: animated)
        item.removeSymbolEffect(ofType: effect, options: options, animated: animated)
    }
    func replace<T: ContentTransitionSymbolEffect & SymbolEffect>(_ item: UIBarButtonItem, _ image: UIImage, _ transition: T, _ options: SymbolEffectOptions) {
        item.setSymbolImage(image, contentTransition: transition, options: options)
    }
    let _: (UIBarButtonItem, SymbolEffectOptions, Bool) -> Void = { $0.removeAllSymbolEffects(options: $1, animated: $2) }
    r.record("compiled", true)
}
