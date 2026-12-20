// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private final class Box<T> {
    var value: T
    var gets = 0
    var sets = 0
    init(_ value: T) { self.value = value }
    var binding: Binding<T> {
        Binding(get: { self.gets += 1; return self.value },
                set: { self.sets += 1; self.value = $0 })
    }
}

@MainActor
func probe_SwiftUI_ViewCore_binding_array_elements(_ r: Recorder) {
    let box = Box([3, 5, 7])
    let binding = box.binding
    r.record("indices", Array(binding.indices))
    r.record("values", binding.map { $0.wrappedValue })
    binding[1].wrappedValue = 9
    r.record("stored", box.value)
    r.record("offset", binding.index(binding.startIndex, offsetBy: 2))
    r.record("distance", binding.distance(from: binding.startIndex, to: binding.endIndex))
}
