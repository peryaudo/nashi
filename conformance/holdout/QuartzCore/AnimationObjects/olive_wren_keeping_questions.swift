// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_olive_wren_keeping_questions(_ r: Recorder) {
    let a = CASpringAnimation(keyPath: "opacity")
    a.damping = 3
    a.setValue(5, forKey: "badge")
    r.record("answers", [a.shouldArchiveValue(forKey: "damping"), a.shouldArchiveValue(forKey: "mass"),
                         a.shouldArchiveValue(forKey: "badge"), a.shouldArchiveValue(forKey: "absent"),
                         a.shouldArchiveValue(forKey: "keyPath")])
}
