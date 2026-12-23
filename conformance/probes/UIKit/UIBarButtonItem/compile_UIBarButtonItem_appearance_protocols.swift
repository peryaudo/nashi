// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_appearance_protocols(_ r: Recorder) {
    func require0<T: UIAccessibilityIdentification>(_ type: T.Type) {}
    require0(UIBarItem.self)
    require0(UIBarButtonItem.self)
    func require1<T: UIAppearance>(_ type: T.Type) {}
    require1(UIBarItem.self)
    require1(UIBarButtonItem.self)
    func requireSource<T: UIPopoverPresentationControllerSourceItem>(_ type: T.Type) {}
    requireSource(UIBarButtonItem.self)
    func requireSpring<T: UISpringLoadedInteractionSupporting>(_ type: T.Type) {}
    requireSpring(UIBarButtonItem.self)
    r.record("compiled", true)
}
