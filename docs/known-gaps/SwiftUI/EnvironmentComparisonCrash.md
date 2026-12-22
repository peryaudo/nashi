<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/EnvironmentComparisonCrash

The public ViewCore probe `environment_default_locale_and_traits` still does not compile.
It awaits UIKit's
`UIView.semanticContentAttribute` property and its type.
See [ViewCore](ViewCore.md) for the existing gap.
