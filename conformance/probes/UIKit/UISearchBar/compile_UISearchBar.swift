// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UISearchBar_compile_UISearchBar(_ r: Recorder) {
    let _: (UISearchBar) -> UIView = { $0 }
    let _: () -> UISearchBar = { UISearchBar() }
    let _: (CGRect) -> UISearchBar = { UISearchBar(frame: $0) }
    let _: (NSCoder) -> UISearchBar? = { UISearchBar(coder: $0) }
    let _: (UISearchBar) -> UIColor? = { $0.tintColor }
    let _: (UISearchBar, UIColor?) -> Void = { $0.tintColor = $1 }
    let _: (UISearchBar) -> String? = { $0.placeholder }
    let _: (UISearchBar, String?) -> Void = { $0.placeholder = $1 }
    let _: (UISearchBar) -> String? = { $0.prompt }
    let _: (UISearchBar, String?) -> Void = { $0.prompt = $1 }
    let _: (UISearchBar) -> String? = { $0.text }
    let _: (UISearchBar, String?) -> Void = { $0.text = $1 }
    let _: (UISearchBar) -> UISearchTextField = { $0.searchTextField }
    let _: (UISearchBar) -> Bool = { $0.isEnabled }
    let _: (UISearchBar, Bool) -> Void = { $0.isEnabled = $1 }
    let _: (UISearchBar) -> UIColor? = { $0.barTintColor }
    let _: (UISearchBar, UIColor?) -> Void = { $0.barTintColor = $1 }
    let _: (UISearchBar) -> UISearchBar.Style = { $0.searchBarStyle }
    let _: (UISearchBar, UISearchBar.Style) -> Void = { $0.searchBarStyle = $1 }
    let _: (UISearchBar) -> Bool = { $0.isTranslucent }
    let _: (UISearchBar, Bool) -> Void = { $0.isTranslucent = $1 }
    let _: (UISearchBar) -> UIBarStyle = { $0.barStyle }
    let _: (UISearchBar, UIBarStyle) -> Void = { $0.barStyle = $1 }
    let _: (UISearchBar) -> Bool = { $0.showsBookmarkButton }
    let _: (UISearchBar, Bool) -> Void = { $0.showsBookmarkButton = $1 }
    let _: (UISearchBar) -> Bool = { $0.showsCancelButton }
    let _: (UISearchBar, Bool) -> Void = { $0.showsCancelButton = $1 }
    let _: (UISearchBar, Bool, Bool) -> Void = { $0.setShowsCancelButton($1, animated: $2) }
    let _: (UISearchBar) -> Bool = { $0.showsSearchResultsButton }
    let _: (UISearchBar, Bool) -> Void = { $0.showsSearchResultsButton = $1 }
    let _: (UISearchBar) -> Bool = { $0.isSearchResultsButtonSelected }
    let _: (UISearchBar, Bool) -> Void = { $0.isSearchResultsButtonSelected = $1 }
    let _: (UISearchBar) -> UIImage? = { $0.backgroundImage }
    let _: (UISearchBar, UIImage?) -> Void = { $0.backgroundImage = $1 }
    let _: (UISearchBar, UIBarPosition, UIBarMetrics) -> UIImage? = { $0.backgroundImage(for: $1, barMetrics: $2) }
    let _: (UISearchBar, UIImage?, UIBarPosition, UIBarMetrics) -> Void = { $0.setBackgroundImage($1, for: $2, barMetrics: $3) }
    let _: (UISearchBar) -> [String]? = { $0.scopeButtonTitles }
    let _: (UISearchBar, [String]?) -> Void = { $0.scopeButtonTitles = $1 }
    let _: (UISearchBar) -> Int = { $0.selectedScopeButtonIndex }
    let _: (UISearchBar, Int) -> Void = { $0.selectedScopeButtonIndex = $1 }
    let _: (UISearchBar) -> Bool = { $0.showsScopeBar }
    let _: (UISearchBar, Bool) -> Void = { $0.showsScopeBar = $1 }
    let _: (UISearchBar, Bool, Bool) -> Void = { $0.setShowsScope($1, animated: $2) }
    let _: (UISearchBar) -> UIImage? = { $0.scopeBarBackgroundImage }
    let _: (UISearchBar, UIImage?) -> Void = { $0.scopeBarBackgroundImage = $1 }
    let _: (UISearchBar) -> Bool = { $0.isLookToDictateEnabled }
    let _: (UISearchBar, Bool) -> Void = { $0.isLookToDictateEnabled = $1 }
    r.record("compiled", true)
}
