// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_conforms_NSItemProviderWriting(_ r: Recorder) {
    func require<T: NSItemProviderWriting>(_: T.Type) {}
    require(UIImage.self)
    r.record("compiles", true)
}
