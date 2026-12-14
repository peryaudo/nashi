// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Model: NSObject, NSKeyValueObservingCustomization {
    @objc dynamic var value = 1

    static func automaticallyNotifiesObservers(for key: AnyKeyPath) -> Bool {
        key != \Model.value
    }

    static func keyPathsAffectingValue(for key: AnyKeyPath) -> Set<AnyKeyPath> {
        []
    }
}

private final class StringObserver: NSObject {
    var values: [Int] = []

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        if let value = change?[.newKey] as? NSNumber {
            values.append(value.intValue)
        }
    }
}

func probe_Foundation_KVO_u26_remove_typed_first(_ r: Recorder) {
    let model = Model()
    let stringObserver = StringObserver()
    let token = model.observe(\.value) { _, _ in }
    model.addObserver(stringObserver, forKeyPath: "value", options: [.new], context: nil)
    token.invalidate()
    model.value = 2
    model.removeObserver(stringObserver, forKeyPath: "value")
    r.record("string_new_values", stringObserver.values)
}
