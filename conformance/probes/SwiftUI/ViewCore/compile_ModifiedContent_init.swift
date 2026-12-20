// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct IdentityModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor
func probe_SwiftUI_ViewCore_compile_ModifiedContent_init(_ r: Recorder) {
    let reference = {
        let _: ModifiedContent<EmptyView, IdentityModifier> = ModifiedContent(content: EmptyView(), modifier: IdentityModifier())
    }
    _ = reference
    r.record("compiles", true)
}
