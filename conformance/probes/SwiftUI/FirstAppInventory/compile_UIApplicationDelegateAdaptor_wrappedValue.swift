// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import UIKit

private final class InventoryDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_UIApplicationDelegateAdaptor_wrappedValue(_ r: Recorder) {
    let reference = {
        let adaptor = UIApplicationDelegateAdaptor(InventoryDelegate.self)
        let _: InventoryDelegate = adaptor.wrappedValue
    }
    _ = reference
    r.record("compiles", true)
}
