// SPDX-License-Identifier: Apache-2.0
// A published property assigned to another one through the Foundation names fires the owner's objectWillChange.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_published_assign_to_published(_ r: Recorder) {
    final class Source: ObservableObject {
        @Published var value = 3
    }
    final class Mirror: ObservableObject {
        @Published var value = 0
    }
    let source = Source()
    let mirror = Mirror()
    var changes = 0
    let cancellable = mirror.objectWillChange.sink { _ in changes += 1 }
    source.$value.assign(to: &mirror.$value)
    source.value = 8
    r.record("mirror", mirror.value)
    r.record("changes", changes)
    withExtendedLifetime(cancellable) {}
}
