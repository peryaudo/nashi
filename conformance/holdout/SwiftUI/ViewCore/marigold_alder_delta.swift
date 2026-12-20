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
private struct Pair { var first: Int; var second: Int }

@MainActor
func probe_SwiftUI_ViewCore_marigold_alder_delta(_ r: Recorder) {
    let box = Box(Pair(first: 12, second: 13))
    let binding = box.binding.second
    r.record("construction", [box.gets, box.sets])
    binding.wrappedValue = -8
    r.record("calls", [box.gets, box.sets])
    r.record("stored", [box.value.first, box.value.second])
}
