// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_open_options_async(_ r: Recorder) {
    let reference = { (app: UIApplication, url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any]) async -> Bool in
        let _: Bool = await app.open(url)
        return await app.open(url, options: options)
    }
    _ = reference
    r.record("compiles", true)
}
