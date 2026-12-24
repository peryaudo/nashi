// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private func needs<T: ListStyle>(_ type: T.Type) {}

@MainActor
func probe_SwiftUI_ListStyling_compile_list_styles(_ r: Recorder) {
    let reference = {
        let _ = List { Text("a") }.listStyle(DefaultListStyle())
        let _ = List { Text("a") }.listStyle(InsetListStyle())
        let _ = List { Text("a") }.listStyle(SidebarListStyle())
        let _ = List { Text("a") }.listStyle(.automatic)
        let _ = List { Text("a") }.listStyle(.inset)
        let _ = List { Text("a") }.listStyle(.sidebar)
    }
    _ = reference
    needs(DefaultListStyle.self)
    needs(InsetListStyle.self)
    needs(SidebarListStyle.self)
    r.record("compiles", true)
}
