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
func probe_SwiftUI_ViewCore_osprey_rosewood_plains(_ r: Recorder) {
    let box = Box<Int?>(nil)
    let empty: Binding<Int>? = Binding(box.binding)
    r.record("nilProjection", empty == nil)
    box.value = -4
    let nonempty: Binding<Int>? = Binding(box.binding)
    r.record("read", nonempty?.wrappedValue)
    nonempty?.wrappedValue = 19
    r.record("stored", box.value)
}
