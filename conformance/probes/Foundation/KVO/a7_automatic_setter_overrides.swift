// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Model: NSObject {
    @objc dynamic var value = 1
    var hooks: [String] = []

    override func willChangeValue(forKey key: String) {
        hooks.append("will " + key)
        super.willChangeValue(forKey: key)
    }

    override func didChangeValue(forKey key: String) {
        hooks.append("did " + key)
        super.didChangeValue(forKey: key)
    }
}

private final class Observer: NSObject {
    var values: [Int] = []

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        if let value = change?[.newKey] as? NSNumber {
            values.append(value.intValue)
        }
    }
}

func probe_Foundation_KVO_a7_automatic_setter_overrides(_ r: Recorder) {
    let model = Model()
    let observer = Observer()
    model.addObserver(observer, forKeyPath: "value", options: [.new], context: nil)
    model.value = 2
    let setterHooks = model.hooks
    model.removeObserver(observer, forKeyPath: "value")
    r.record("setter_hooks", setterHooks)
    r.record("new_values", observer.values)
}
