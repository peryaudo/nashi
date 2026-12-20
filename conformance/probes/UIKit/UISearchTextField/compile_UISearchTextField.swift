// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UISearchTextField_compile_UISearchTextField(_ r: Recorder) {
    let _: (UISearchTextField) -> UITextField = { $0 }
    let _: (UISearchTextField) -> Bool = { $0.allowsDeletingTokens }
    let _: (UISearchTextField, Bool) -> Void = { $0.allowsDeletingTokens = $1 }
    let _: (UISearchTextField) -> Bool = { $0.allowsCopyingTokens }
    let _: (UISearchTextField, Bool) -> Void = { $0.allowsCopyingTokens = $1 }
    let _: (UISearchTextField) -> UIColor? = { $0.tokenBackgroundColor }
    let _: (UISearchTextField, UIColor?) -> Void = { $0.tokenBackgroundColor = $1 }
    r.record("compiled", true)
}
