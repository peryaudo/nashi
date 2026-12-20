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
func probe_SwiftUI_ViewCore_ivory_petal_sky(_ r: Recorder) {
    let box = Box(22)
    let binding = box.binding
    r.record("construction", [box.gets, box.sets])
    r.record("read", binding.wrappedValue)
    r.record("afterRead", [box.gets, box.sets])
    binding.wrappedValue = 15
    r.record("afterWrite", [box.gets, box.sets])
    r.record("stored", box.value)
}
