// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

func probe_SwiftUI_Animations_transaction_properties(_ r: Recorder) {
    var plain = Transaction()
    r.record("plainAnimationIsNil", plain.animation == nil)
    r.record("plainDisables", plain.disablesAnimations)
    plain.animation = .linear
    plain.disablesAnimations = true
    r.record("setAnimation", plain.animation == .linear)
    r.record("setDisables", plain.disablesAnimations)
    let made = Transaction(animation: .easeIn)
    r.record("madeAnimation", made.animation == .easeIn)
    r.record("madeDisables", made.disablesAnimations)
    r.record("madeWithNil", Transaction(animation: nil).animation == nil)
    var copy = made
    copy.animation = nil
    r.record("copyIsIndependent", made.animation == .easeIn && copy.animation == nil)
}
