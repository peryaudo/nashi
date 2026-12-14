// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Model: NSObject {
    @objc dynamic var value = 10
}

private final class Observer: NSObject {
    var phases: [String] = []
    var onPrior: (() -> Void)?

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        let prior = (change?[.notificationIsPriorKey] as? NSNumber)?.boolValue == true
        phases.append(prior ? "prior" : "after")
        if prior {
            onPrior?()
        }
    }
}

func probe_Foundation_KVO_u25_replace_registration_during_prior(_ r: Recorder) {
    let model = Model()
    let original = Observer()
    let replacement = Observer()
    var replaced = false
    original.onPrior = { [unowned model, unowned original] in
        guard !replaced else { return }
        replaced = true
        model.removeObserver(original, forKeyPath: "value")
        model.addObserver(replacement, forKeyPath: "value", options: [.prior], context: nil)
    }
    model.addObserver(original, forKeyPath: "value", options: [.prior], context: nil)

    model.value = 20
    r.record("original_first_change", original.phases)
    r.record("replacement_first_change", replacement.phases)

    original.phases.removeAll()
    replacement.phases.removeAll()
    model.value = 30
    r.record("original_second_change", original.phases)
    r.record("replacement_second_change", replacement.phases)

    if replaced {
        model.removeObserver(replacement, forKeyPath: "value")
    } else {
        model.removeObserver(original, forKeyPath: "value")
    }
}
