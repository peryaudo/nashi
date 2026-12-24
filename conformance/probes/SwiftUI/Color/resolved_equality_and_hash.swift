// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_resolved_equality_and_hash(_ r: Recorder) {
    let base = Color.Resolved(red: 0.2, green: 0.4, blue: 0.6)
    let same = Color.Resolved(red: 0.2, green: 0.4, blue: 0.6)
    var nudged = base
    nudged.red = Float(0.2).nextUp
    var faded = base
    faded.opacity = 0.5
    for (name, other) in [("same", same), ("nudged", nudged), ("faded", faded)] {
        r.record(name + ".equal", base == other)
        r.record(name + ".sameHash", base.hashValue == other.hashValue)
    }
}
