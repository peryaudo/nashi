<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/EnvironmentComparisonCrash

The public ViewCore probe `environment_default_locale_and_traits` still does not compile.
It awaits UIKit's `UIWindow.overrideUserInterfaceStyle` and
`UIView.semanticContentAttribute` properties and their trait types.
See [ViewCore](ViewCore.md) for the existing gap.
