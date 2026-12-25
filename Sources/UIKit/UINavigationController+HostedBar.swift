// SPDX-License-Identifier: Apache-2.0

// Nashi-owned Swift ABI entry point: SwiftUI hides the bar of the controller it hosts, and no
// setter of UIKit hides one here.
@_silgen_name("_NashiSetHostedNavigationBarHidden")
@usableFromInline
@MainActor internal func nashiSetHostedNavigationBarHidden(_ controller: UINavigationController, _ hidden: Bool) {
    controller.hostedBarHidden = hidden
}
