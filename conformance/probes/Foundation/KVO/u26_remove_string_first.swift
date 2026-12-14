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
    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {}
}

private final class TypedLog: @unchecked Sendable {
    var values: [Int] = []
}

func probe_Foundation_KVO_u26_remove_string_first(_ r: Recorder) {
    let model = Model()
    let stringObserver = StringObserver()
    let typedLog = TypedLog()
    model.addObserver(stringObserver, forKeyPath: "value", options: [], context: nil)
    let token = model.observe(\.value, options: [.new]) { _, change in
        if let newValue = change.newValue {
            typedLog.values.append(newValue)
        }
    }
    model.removeObserver(stringObserver, forKeyPath: "value")
    model.value = 2
    token.invalidate()
    r.record("typed_new_values", typedLog.values)
}
