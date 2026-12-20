// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_pocket_holds_pebbles(_ r: Recorder) {
    var route = NavigationPath([4, 5])
    route.append("six")
    r.record("count", route.count)
    route.removeLast(3)
    r.record("empty", route.isEmpty)
}
