// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_binding_array_empty(_ r: Recorder) {
    let binding = Binding.constant([Int]())
    r.record("indices", Array(binding.indices))
    r.record("empty", binding.isEmpty)
    r.record("distance", binding.distance(from: binding.startIndex, to: binding.endIndex))
}
