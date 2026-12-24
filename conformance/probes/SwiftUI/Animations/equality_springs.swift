// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

func probe_SwiftUI_Animations_equality_springs(_ r: Recorder) {
    r.record("callIsResponseForm", Animation.spring() == .spring(response: 0.5, dampingFraction: 0.825))
    r.record("callIsDurationForm", Animation.spring() == .spring(duration: 0.5, bounce: 0))
    r.record("propertyIsResponseForm", Animation.spring == .spring(response: 0.5, dampingFraction: 0.825))
    r.record("propertyIsDurationForm", Animation.spring == .spring(duration: 0.5, bounce: 0))
    r.record("interactiveCallIsResponseForm", Animation.interactiveSpring() == .interactiveSpring(response: 0.15, dampingFraction: 0.86, blendDuration: 0.25))
    r.record("interactiveCallIsDurationForm", Animation.interactiveSpring() == .interactiveSpring(duration: 0.15, extraBounce: 0))
    r.record("interactivePropertyIsResponseForm", Animation.interactiveSpring == .interactiveSpring(response: 0.15, dampingFraction: 0.86, blendDuration: 0.25))
    r.record("smoothIsStillSpring", Animation.smooth == .spring(duration: 0.5, bounce: 0))
    r.record("smoothCall", Animation.smooth == .smooth(duration: 0.5, extraBounce: 0))
    r.record("snappyCall", Animation.snappy == .snappy())
    r.record("bouncyCall", Animation.bouncy == .bouncy(duration: 0.5, extraBounce: 0))
    r.record("bouncyAsSpring", Animation.bouncy == .spring(duration: 0.5, bounce: 0.3))
    r.record("defaultSelf", Animation.default == Animation.default)
    r.record("defaultAsSpring", Animation.default == .spring(response: 0.55, dampingFraction: 1))
    r.record("interpolatingPropertyIsTimed", Animation.interpolatingSpring == .interpolatingSpring(duration: 0.5, bounce: 0))
    r.record("interpolatingSame", Animation.interpolatingSpring(stiffness: 100, damping: 10) == .interpolatingSpring(mass: 1, stiffness: 100, damping: 10, initialVelocity: 0))
    r.record("blendDiffers", Animation.spring(response: 0.5, dampingFraction: 0.825, blendDuration: 1) == .spring(response: 0.5, dampingFraction: 0.825))
    r.record("responseAsDuration", Animation.spring(response: 0.5, dampingFraction: 1) == .spring(duration: 0.5, bounce: 0))
}
