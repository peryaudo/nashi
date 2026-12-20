// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_compile_link_overloads(_ r: Recorder) {
    struct Token: Hashable { let id: Int }
    let reference = {
        let key: LocalizedStringKey = "Open"
        let string: String = "Open"
        let _: NavigationLink<EmptyView, Never> = NavigationLink(value: Token(id: 1)) { EmptyView() }
        let _: NavigationLink<EmptyView, Never> = NavigationLink(value: 1) { EmptyView() }
        let _: NavigationLink<Text, Never> = NavigationLink(key, value: Token(id: 1))
        let _: NavigationLink<Text, Never> = NavigationLink(key, value: 1)
        let _: NavigationLink<Text, Never> = NavigationLink(string, value: Token(id: 1))
        let _: NavigationLink<Text, Never> = NavigationLink(string, value: 1)
        let _: NavigationLink<Text, EmptyView> = NavigationLink(key) { EmptyView() }
        let _: NavigationLink<Text, EmptyView> = NavigationLink(string) { EmptyView() }
        let _: NavigationLink<EmptyView, EmptyView> = NavigationLink { EmptyView() } label: { EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
