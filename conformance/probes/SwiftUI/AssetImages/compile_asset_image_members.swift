// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AssetImages_compile_asset_image_members(_ r: Recorder) {
    let reference = { (bundle: Bundle) in
        let _: Image = Image("name")
        let _: Image = Image("name", bundle: bundle)
        let _: Image = Image("name", bundle: nil)
        let _: Image = Image("name").renderingMode(Image.TemplateRenderingMode.template)
        let _: Image = Image("name").renderingMode(.original)
        let _: Image = Image("name").renderingMode(nil)
        let _: Image = Image("name").interpolation(Image.Interpolation.none)
        let _: Image = Image("name").interpolation(.low)
        let _: Image = Image("name").interpolation(.medium)
        let _: Image = Image("name").interpolation(.high)
        _ = Color.red.scaledToFit()
        _ = Color.red.scaledToFill()
        _ = Color.red.aspectRatio(CGSize(width: 3, height: 2), contentMode: .fit)
    }
    _ = reference
    r.record("compiles", true)
}
