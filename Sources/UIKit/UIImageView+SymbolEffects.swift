// SPDX-License-Identifier: Apache-2.0

// docs/spec/Symbols/SymbolEffects.md, "What UIImageView takes".

import Foundation
import Symbols
internal import NashiRuntime

public typealias UISymbolEffectCompletion = (UISymbolEffectCompletionContext) -> Void

@MainActor
public struct UISymbolEffectCompletionContext: Sendable {
    public var effect: any SymbolEffect { nashiUnimplemented("UISymbolEffectCompletionContext.effect") }
    public var isFinished: Bool { nashiUnimplemented("UISymbolEffectCompletionContext.isFinished") }
    public var sender: AnyObject? { nashiUnimplemented("UISymbolEffectCompletionContext.sender") }
}

extension UIImageView {
    public func addSymbolEffect(_ effect: some IndefiniteSymbolEffect & SymbolEffect, options: SymbolEffectOptions = .default,
                                animated: Bool = true, completion: UISymbolEffectCompletion? = nil) {
        nashiUnimplemented("UIImageView.addSymbolEffect(_:options:animated:completion:)")
    }

    public func addSymbolEffect(_ effect: some DiscreteSymbolEffect & IndefiniteSymbolEffect & SymbolEffect,
                                options: SymbolEffectOptions = .default, animated: Bool = true,
                                completion: UISymbolEffectCompletion? = nil) {
        nashiUnimplemented("UIImageView.addSymbolEffect(_:options:animated:completion:)")
    }

    public func addSymbolEffect(_ effect: some DiscreteSymbolEffect & SymbolEffect, options: SymbolEffectOptions = .default,
                                animated: Bool = true, completion: UISymbolEffectCompletion? = nil) {
        nashiUnimplemented("UIImageView.addSymbolEffect(_:options:animated:completion:)")
    }

    public func removeSymbolEffect(ofType effect: some IndefiniteSymbolEffect & SymbolEffect,
                                   options: SymbolEffectOptions = .default, animated: Bool = true,
                                   completion: UISymbolEffectCompletion? = nil) {
        nashiUnimplemented("UIImageView.removeSymbolEffect(ofType:options:animated:completion:)")
    }

    public func removeSymbolEffect(ofType effect: some DiscreteSymbolEffect & IndefiniteSymbolEffect & SymbolEffect,
                                   options: SymbolEffectOptions = .default, animated: Bool = true,
                                   completion: UISymbolEffectCompletion? = nil) {
        nashiUnimplemented("UIImageView.removeSymbolEffect(ofType:options:animated:completion:)")
    }

    public func removeSymbolEffect(ofType effect: some DiscreteSymbolEffect & SymbolEffect,
                                   options: SymbolEffectOptions = .default, animated: Bool = true,
                                   completion: UISymbolEffectCompletion? = nil) {
        nashiUnimplemented("UIImageView.removeSymbolEffect(ofType:options:animated:completion:)")
    }

    public func setSymbolImage(_ image: UIImage, contentTransition: some ContentTransitionSymbolEffect & SymbolEffect,
                               options: SymbolEffectOptions = .default, completion: UISymbolEffectCompletion? = nil) {
        nashiUnimplemented("UIImageView.setSymbolImage(_:contentTransition:options:completion:)")
    }

    public func removeAllSymbolEffects(options: SymbolEffectOptions = .default, animated: Bool = true) {
        nashiUnimplemented("UIImageView.removeAllSymbolEffects(options:animated:)")
    }
}
