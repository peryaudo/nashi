// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import UIKit

private final class InventoryDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_UIApplicationDelegateAdaptor(_ r: Recorder) {
    let compile = {
        func require0<T: DynamicProperty>(_ type: T.Type) {}
        require0(UIApplicationDelegateAdaptor<InventoryDelegate>.self)
        func require1<T: Sendable>(_ type: T.Type) {}
        require1(UIApplicationDelegateAdaptor<InventoryDelegate>.self)
        func require2<T: SendableMetatype>(_ type: T.Type) {}
        require2(UIApplicationDelegateAdaptor<InventoryDelegate>.self)
    }
    _ = compile
    r.record("compiles", true)
}
