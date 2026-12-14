// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Leaf: NSObject {
    @objc dynamic var number: Int

    init(_ number: Int) {
        self.number = number
    }
}

private final class Model: NSObject, NSKeyValueObservingCustomization {
    @objc dynamic var leaf = Leaf(1)

    static func automaticallyNotifiesObservers(for key: AnyKeyPath) -> Bool {
        key != \Model.leaf
    }

    static func keyPathsAffectingValue(for key: AnyKeyPath) -> Set<AnyKeyPath> {
        []
    }
}

private final class PathObserver: NSObject {
    var values: [Int] = []

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        if let value = change?[.newKey] as? NSNumber {
            values.append(value.intValue)
        }
    }
}

private final class TypedLog: @unchecked Sendable {
    var values: [Int] = []
}

func probe_Foundation_KVO_u26_path_registration_first(_ r: Recorder) {
    let model = Model()
    let pathObserver = PathObserver()
    let typedLog = TypedLog()
    model.addObserver(pathObserver, forKeyPath: "leaf.number", options: [.new], context: nil)
    let token = model.observe(\.leaf, options: [.new]) { _, change in
        if let newValue = change.newValue {
            typedLog.values.append(newValue.number)
        }
    }
    model.leaf = Leaf(2)
    token.invalidate()
    model.removeObserver(pathObserver, forKeyPath: "leaf.number")
    r.record("path_new_values", pathObserver.values)
    r.record("typed_new_leaf_numbers", typedLog.values)
}
