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
func probe_SwiftUI_ViewCore_cobalt_willow_tide(_ r: Recorder) {
    let box = Box([12, 16])
    let binding = box.binding
    r.record("indices", Array(binding.indices))
    r.record("values", binding.map { $0.wrappedValue })
    binding[0].wrappedValue = 20
    r.record("stored", box.value)
    r.record("offset", binding.index(binding.startIndex, offsetBy: 1))
    r.record("distance", binding.distance(from: binding.startIndex, to: binding.endIndex))
}
