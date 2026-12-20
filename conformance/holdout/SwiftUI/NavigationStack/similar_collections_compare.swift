// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_similar_collections_compare(_ r: Recorder) {
    let a = NavigationPath([4, 6])
    r.record("equal", [a == NavigationPath([4, 6]), a == NavigationPath([6, 4])])
}
