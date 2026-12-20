// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_chartreuse_lagoon_stone(_ r: Recorder) {
    let binding = Binding.constant(-9)
    binding.wrappedValue = 21
    r.record("value", binding.wrappedValue)
    binding.projectedValue.wrappedValue = 34
    r.record("projected", binding.wrappedValue)
}
