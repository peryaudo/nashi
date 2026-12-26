// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_hearing_ear_constants(_ r: Recorder) {
    typealias Ear = UIAccessibility.HearingDeviceEar
    r.record("left", Ear.left.rawValue)
    r.record("right", Ear.right.rawValue)
    r.record("both", Ear.both.rawValue)
    r.record("bothIsUnion", Ear.both == [Ear.left, Ear.right])
    r.record("bothContainsLeft", Ear.both.contains(.left))
    r.record("leftContainsRight", Ear.left.contains(.right))
    r.record("empty", Ear([]).rawValue)
    r.record("unnamed", Ear(rawValue: 16).rawValue)
}
