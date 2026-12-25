// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_Covers_orchid_bridge_keeper(_ r: Recorder) {
    r.record("tallHeights", PresentationDetent.height(150) == PresentationDetent.height(150))
    r.record("differentFractions", PresentationDetent.fraction(0.3) == PresentationDetent.fraction(0.4))
    r.record("largeByFraction", PresentationDetent.large == PresentationDetent.fraction(1))
    r.record("mediumByHeight", PresentationDetent.medium == PresentationDetent.height(400))
    let set: Set<PresentationDetent> = [.medium, .medium, .height(120), .height(121)]
    r.record("setCount", set.count)
}
