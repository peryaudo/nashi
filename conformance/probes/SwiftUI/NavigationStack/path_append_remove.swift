// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_path_append_remove(_ r: Recorder) {
    var path = NavigationPath()
    var counts = [path.count]
    var empty = [path.isEmpty]
    path.append(1); counts.append(path.count); empty.append(path.isEmpty)
    path.append("two"); counts.append(path.count); empty.append(path.isEmpty)
    path.append(3); counts.append(path.count); empty.append(path.isEmpty)
    path.removeLast(0); counts.append(path.count); empty.append(path.isEmpty)
    path.removeLast(); counts.append(path.count); empty.append(path.isEmpty)
    path.removeLast(2); counts.append(path.count); empty.append(path.isEmpty)
    r.record("counts", counts)
    r.record("empty", empty)
}
