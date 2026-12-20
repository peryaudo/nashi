// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Controls_compile_control_members(_ r: Recorder) {
    let reference = { (image: UIImage) in
        let _: Button<Color> = Button(action: {}) { Color.red }
        _ = ProgressView()
        let _: Image = Image(uiImage: image).resizable()
        let _: Image = Image(uiImage: image).resizable(capInsets: EdgeInsets(), resizingMode: .tile)
        _ = Image(uiImage: image).resizable().aspectRatio(contentMode: .fill)
        _ = Color.red.onTapGesture(count: 2, perform: {}).blur(radius: 3, opaque: true)
    }
    _ = reference
    r.record("compiles", true)
}
