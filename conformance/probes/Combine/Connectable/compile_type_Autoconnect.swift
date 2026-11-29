// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Autoconnect is a class nested in Publishers with the generic parameters its page shows.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_type_Autoconnect(_ r: Recorder) {
    func make<U: ConnectablePublisher>(_: Publishers.Autoconnect<U>.Type) {}
    make(Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>>.self)
    func object<T: AnyObject>(_: T.Type) {}
    object(Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>>.self)
    r.record("compiles", true)
}
