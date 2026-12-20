// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import UIKit

private final class InventoryDelegate: NSObject, UIApplicationDelegate {}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_UIApplicationDelegateAdaptor_init(_ r: Recorder) {
    let reference = {
        let _: UIApplicationDelegateAdaptor<InventoryDelegate> = UIApplicationDelegateAdaptor()
        let _: UIApplicationDelegateAdaptor<InventoryDelegate> = UIApplicationDelegateAdaptor(InventoryDelegate.self)
    }
    _ = reference
    r.record("compiles", true)
}
