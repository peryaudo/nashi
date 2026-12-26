// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_conforms_UIItemProviderPresentationSizeProviding(_ r: Recorder) {
    func require<T: UIItemProviderPresentationSizeProviding>(_: T.Type) {}
    require(UIImage.self)
    let _: (any UIItemProviderPresentationSizeProviding) -> CGSize = { $0.preferredPresentationSizeForItemProvider }
    let _: (UIImage) -> CGSize = { $0.preferredPresentationSizeForItemProvider }
    r.record("compiles", true)
}
