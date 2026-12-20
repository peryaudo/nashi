// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_binding_constant_write(_ r: Recorder) {
    let binding = Binding.constant(10)
    binding.wrappedValue = 20
    r.record("value", binding.wrappedValue)
    binding.projectedValue.wrappedValue = 30
    r.record("projected", binding.wrappedValue)
}
