// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_EnvironmentTraits_content_sizes_order(_ r: Recorder) {
    let values = Array(ContentSizeCategory.allCases)
    r.record("count", values.count)
    r.record("order", values.map { String(describing: $0) })
}
