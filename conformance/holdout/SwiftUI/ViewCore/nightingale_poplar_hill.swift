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
func probe_SwiftUI_ViewCore_nightingale_poplar_hill(_ r: Recorder) {
    let box = Box(-3)
    let optional: Binding<Int?> = Binding(box.binding)
    r.record("initial", optional.wrappedValue)
    optional.wrappedValue = 18
    r.record("base", box.value)
}
