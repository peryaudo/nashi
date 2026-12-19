// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_Snapshot_nested_views(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 60))
    root.backgroundColor = .white
    root.tintColor = .red

    let child = UIView(frame: CGRect(x: 12, y: 8, width: 54, height: 40))
    child.backgroundColor = .blue
    child.alpha = 0.75
    child.layer.cornerRadius = 4
    root.addSubview(child)

    let grandchild = UIView(frame: CGRect(x: 5, y: 7, width: 20, height: 16))
    grandchild.backgroundColor = .green
    grandchild.tintColor = .black
    grandchild.isHidden = true
    child.addSubview(grandchild)

    r.snapshot("tree", root, size: CGSize(width: 100, height: 80))
}
