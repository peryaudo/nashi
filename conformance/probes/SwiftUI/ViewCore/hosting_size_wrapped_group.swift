// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Wrapper<Inner: View>: View {
    let inner: Inner
    var body: some View {
        Group { inner }
    }
}

private struct WrappingModifier: ViewModifier {
    func body(content: Content) -> some View {
        Wrapper(inner: content)
    }
}

@MainActor
func probe_SwiftUI_ViewCore_hosting_size_wrapped_group(_ r: Recorder) {
    let group = Group { Color.red; Color(UIColor.blue) }.modifier(WrappingModifier())
    let alone = UIHostingController(rootView: group)
    let beside = UIHostingController(rootView: Group { group; Color.clear })
    let proposals = [CGSize.zero, CGSize(width: 100, height: 50),
                     CGSize(width: CGFloat.infinity, height: CGFloat.infinity)]
    for (index, proposal) in proposals.enumerated() {
        let a = alone.sizeThatFits(in: proposal)
        let b = beside.sizeThatFits(in: proposal)
        r.record("alone" + String(index), [Double(a.width), Double(a.height)])
        r.record("beside" + String(index), [Double(b.width), Double(b.height)])
        r.record("loaded" + String(index), [alone.isViewLoaded, beside.isViewLoaded])
    }
}
