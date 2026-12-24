// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

func probe_SwiftUI_Animations_equality_modifiers(_ r: Recorder) {
    r.record("delaySame", Animation.linear.delay(1) == Animation.linear.delay(1))
    r.record("delayHashSame", Animation.linear.delay(1).hashValue == Animation.linear.delay(1).hashValue)
    r.record("delayZero", Animation.linear.delay(0) == Animation.linear)
    r.record("delayDiffers", Animation.linear.delay(1) == Animation.linear.delay(2))
    r.record("speedOne", Animation.linear.speed(1) == Animation.linear)
    r.record("speedSame", Animation.linear.speed(2) == Animation.linear.speed(2))
    r.record("speedAsDuration", Animation.linear(duration: 1).speed(2) == .linear(duration: 0.5))
    r.record("repeatDefaultReverses", Animation.linear.repeatCount(2) == Animation.linear.repeatCount(2, autoreverses: true))
    r.record("repeatReverseDiffers", Animation.linear.repeatCount(2) == Animation.linear.repeatCount(2, autoreverses: false))
    r.record("foreverDefaultReverses", Animation.linear.repeatForever() == Animation.linear.repeatForever(autoreverses: true))
    r.record("foreverAgainstCount", Animation.linear.repeatForever() == Animation.linear.repeatCount(2))
    r.record("order", Animation.linear.delay(1).speed(2) == Animation.linear.speed(2).delay(1))
}
