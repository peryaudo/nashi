// SPDX-License-Identifier: Apache-2.0
// U15: whether a three-component observation follows a replaced intermediate object.
import Foundation
import ProbeKit

private final class Leaf: NSObject {
    @objc dynamic var number: Int

    init(_ number: Int) {
        self.number = number
    }
}

private final class Branch: NSObject {
    @objc dynamic var leaf = Leaf(11)
}

private final class Root: NSObject {
    @objc dynamic var branch = Branch()
}

private final class Observer: NSObject {
    var log: [String] = []

    override func observeValue(
        forKeyPath keyPath: String?, of object: Any?,
        change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?
    ) {
        let old = (change?[.oldKey] as? NSNumber)?.intValue
        let new = (change?[.newKey] as? NSNumber)?.intValue
        log.append("\(keyPath ?? "nil") \(old.map(String.init) ?? "absent") \(new.map(String.init) ?? "absent")")
    }
}

func probe_Foundation_KVO_u15_three_component_path(_ r: Recorder) {
    let root = Root()
    let observer = Observer()
    let original = root.branch.leaf
    let replacement = Leaf(24)
    let path = "branch.leaf.number"
    root.addObserver(observer, forKeyPath: path, options: [.old, .new], context: nil)
    observer.log.append("original leaf")
    original.number = 15
    observer.log.append("replace leaf")
    root.branch.leaf = replacement
    observer.log.append("detached leaf")
    original.number = 18
    observer.log.append("replacement leaf")
    replacement.number = 29
    root.removeObserver(observer, forKeyPath: path)
    r.record("log", observer.log)
}
