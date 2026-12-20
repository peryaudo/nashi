// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_EnvironmentTraits_directions_endpoints(_ r: Recorder) {
    let values = Array(LayoutDirection.allCases)
    r.record("first", values.first.map { String(describing: $0) })
    r.record("last", values.last.map { String(describing: $0) })
}
