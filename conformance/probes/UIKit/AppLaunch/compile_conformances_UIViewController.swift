// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_conformances_UIViewController(_ r: Recorder) {
    func require<T: NSCoding>(_: T.Type) {}
    require(UIViewController.self)
    let _: (UIViewController, NSCoder) -> Void = { $0.encode(with: $1) }
    r.record("compiled", true)
}
