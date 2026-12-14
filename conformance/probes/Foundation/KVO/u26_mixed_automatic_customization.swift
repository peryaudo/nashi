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

private final class TypedLog: @unchecked Sendable {
    var values: [Int] = []
}

func probe_Foundation_KVO_u26_mixed_automatic_customization(_ r: Recorder) {
    let model = Model()
    let stringObserver = StringObserver()
    let typedLog = TypedLog()
    model.addObserver(stringObserver, forKeyPath: "value", options: [.new], context: nil)
    let token = model.observe(\.value, options: [.new]) { _, change in
        if let newValue = change.newValue {
            typedLog.values.append(newValue)
        }
    }
    model.value = 2
    token.invalidate()
    model.removeObserver(stringObserver, forKeyPath: "value")
    r.record("string_new_values", stringObserver.values)
    r.record("typed_new_values", typedLog.values)
}
