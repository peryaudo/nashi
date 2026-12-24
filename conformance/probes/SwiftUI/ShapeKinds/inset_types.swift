// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_inset_types(_ r: Recorder) {
    func differs<S: InsettableShape>(_ shape: S) -> [Bool] {
        let once = shape.inset(by: 1)
        let twice = once.inset(by: 1)
        return [type(of: once) == S.self, type(of: twice) == type(of: once)]
    }
    r.record("circle", differs(Circle()))
    r.record("ellipse", differs(Ellipse()))
    r.record("capsule", differs(Capsule()))
    r.record("uneven", differs(UnevenRoundedRectangle()))
}
