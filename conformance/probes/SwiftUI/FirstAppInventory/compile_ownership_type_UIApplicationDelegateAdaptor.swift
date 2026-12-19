// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import UIKit

private final class FirstAppOwnershipDelegate: NSObject, UIKit.UIApplicationDelegate {}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_UIApplicationDelegateAdaptor(_ r: Recorder) {
    _ = SwiftUI.UIApplicationDelegateAdaptor<FirstAppOwnershipDelegate>.self
    r.record("compiles", true)
}
