// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UIOpenURLContext_url(_ r: Recorder) {
    let reference = { (context: UIKit.UIOpenURLContext) -> Foundation.URL in context.url }
    _ = reference
    r.record("compiles", true)
}
