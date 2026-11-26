// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a cancellable hashes as the identifier of its object does.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_hash_matches_object_identifier(_ r: Recorder) {
    let cancellable = AnyCancellable {}
    var own = Hasher()
    cancellable.hash(into: &own)
    var identifier = Hasher()
    ObjectIdentifier(cancellable).hash(into: &identifier)
    r.record("hash(into:) matches", own.finalize() == identifier.finalize())
    r.record("hashValue matches", cancellable.hashValue == ObjectIdentifier(cancellable).hashValue)
}
